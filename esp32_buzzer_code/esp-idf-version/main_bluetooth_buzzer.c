/*
 * ESP32 Bluetooth Buzzer Controller - ESP-IDF Version
 * 
 * This file should be placed in: bluetooth_buzzer/main/bluetooth_buzzer.c
 * 
 * Receives Bluetooth Classic SPP commands from Flutter app and controls
 * a buzzer on GPIO 23 with minimal latency.
 * 
 * Protocol:
 *   0x01 = Buzzer ON
 *   0x00 = Buzzer OFF
 * 
 * Expected latency: 25-60ms from Flutter tap to buzzer activation
 */

#include <stdint.h>
#include <string.h>
#include <stdbool.h>
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "esp_log.h"
#include "esp_bt.h"
#include "esp_bt_main.h"
#include "esp_gap_bt_api.h"
#include "esp_bt_device.h"
#include "esp_spp_api.h"
#include "driver/gpio.h"

// Configuration
#define DEVICE_NAME         "RefereeWhistle"
#define BUZZER_GPIO         GPIO_NUM_23
#define SPP_SERVER_NAME     "SPP_SERVER"

// Logging tag
static const char *TAG = "BLUETOOTH_BUZZER";

// SPP connection handle
static uint32_t spp_handle = 0;

/*
 * Initialize GPIO for buzzer control
 */
static void gpio_init_buzzer(void)
{
    gpio_config_t io_conf = {
        .pin_bit_mask = (1ULL << BUZZER_GPIO),
        .mode = GPIO_MODE_OUTPUT,
        .pull_up_en = GPIO_PULLUP_DISABLE,
        .pull_down_en = GPIO_PULLDOWN_DISABLE,
        .intr_type = GPIO_INTR_DISABLE,
    };
    gpio_config(&io_conf);
    
    // Start with buzzer off
    gpio_set_level(BUZZER_GPIO, 0);
    
    ESP_LOGI(TAG, "GPIO %d initialized for buzzer control", BUZZER_GPIO);
}

/*
 * Control buzzer based on command
 * This is the critical path - kept minimal for low latency
 */
static inline void buzzer_control(uint8_t command)
{
    if (command == 0x01) {
        gpio_set_level(BUZZER_GPIO, 1);  // Buzzer ON
        ESP_LOGD(TAG, "Buzzer ON");
    } else {
        gpio_set_level(BUZZER_GPIO, 0);  // Buzzer OFF
        if (command == 0x00) {
            ESP_LOGD(TAG, "Buzzer OFF");
        } else {
            ESP_LOGW(TAG, "Unknown command: 0x%02X, turning buzzer OFF", command);
        }
    }
}

/*
 * SPP callback function - handles Bluetooth events
 */
static void esp_spp_cb(esp_spp_cb_event_t event, esp_spp_cb_param_t *param)
{
    switch (event) {
    case ESP_SPP_INIT_EVT:
        ESP_LOGI(TAG, "SPP initialized");
        // Start SPP server
        esp_spp_start_srv(ESP_SPP_SEC_NONE, ESP_SPP_ROLE_SLAVE, 0, SPP_SERVER_NAME);
        break;
        
    case ESP_SPP_DISCOVERY_COMP_EVT:
        ESP_LOGI(TAG, "SPP discovery complete");
        break;
        
    case ESP_SPP_OPEN_EVT:
        ESP_LOGI(TAG, "SPP client connected");
        break;
        
    case ESP_SPP_CLOSE_EVT:
        ESP_LOGI(TAG, "SPP client disconnected");
        spp_handle = 0;
        // Turn off buzzer on disconnect (safety)
        gpio_set_level(BUZZER_GPIO, 0);
        break;
        
    case ESP_SPP_START_EVT:
        ESP_LOGI(TAG, "SPP server started");
        break;
        
    case ESP_SPP_CL_INIT_EVT:
        ESP_LOGI(TAG, "SPP client initiated");
        break;
        
    case ESP_SPP_DATA_IND_EVT:
        // Data received - this is the critical path for low latency
        if (param->data_ind.len > 0) {
            // Get first byte (our command)
            uint8_t command = param->data_ind.data[0];
            
            // Control buzzer immediately (no delays)
            buzzer_control(command);
            
            // Store handle for potential replies
            spp_handle = param->data_ind.handle;
        }
        break;
        
    case ESP_SPP_CONG_EVT:
        ESP_LOGD(TAG, "SPP connection congestion");
        break;
        
    case ESP_SPP_WRITE_EVT:
        ESP_LOGD(TAG, "SPP write complete");
        break;
        
    case ESP_SPP_SRV_OPEN_EVT:
        ESP_LOGI(TAG, "SPP server connection opened, handle: %"PRIu32, param->srv_open.handle);
        spp_handle = param->srv_open.handle;
        break;
        
    default:
        ESP_LOGD(TAG, "SPP event: %d", event);
        break;
    }
}

/*
 * GAP callback function - handles pairing and discovery
 */
static void esp_bt_gap_cb(esp_bt_gap_cb_event_t event, esp_bt_gap_cb_param_t *param)
{
    switch (event) {
    case ESP_BT_GAP_AUTH_CMPL_EVT: {
        if (param->auth_cmpl.stat == ESP_BT_STATUS_SUCCESS) {
            ESP_LOGI(TAG, "Authentication success: %s", param->auth_cmpl.device_name);
        } else {
            ESP_LOGE(TAG, "Authentication failed, status: %d", param->auth_cmpl.stat);
        }
        break;
    }
    case ESP_BT_GAP_PIN_REQ_EVT: {
        ESP_LOGI(TAG, "PIN request, responding with default PIN");
        esp_bt_pin_code_t pin_code = {'1', '2', '3', '4'};
        esp_bt_gap_pin_reply(param->pin_req.bda, true, 4, pin_code);
        break;
    }
    case ESP_BT_GAP_MODE_CHG_EVT:
        ESP_LOGI(TAG, "Bluetooth mode changed to: %d", param->mode_chg.mode);
        break;
    default:
        ESP_LOGD(TAG, "GAP event: %d", event);
        break;
    }
}

/*
 * Initialize Bluetooth Classic
 */
static esp_err_t bluetooth_init(void)
{
    esp_err_t ret;
    
    // Release BLE memory (we only need Classic Bluetooth)
    ret = esp_bt_controller_mem_release(ESP_BT_MODE_BLE);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Bluetooth controller release BLE memory failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    // Initialize Bluetooth controller with Classic mode
    esp_bt_controller_config_t bt_cfg = BT_CONTROLLER_INIT_CONFIG_DEFAULT();
    ret = esp_bt_controller_init(&bt_cfg);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Bluetooth controller init failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    ret = esp_bt_controller_enable(ESP_BT_MODE_CLASSIC_BT);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Bluetooth controller enable failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    // Initialize Bluedroid stack
    ret = esp_bluedroid_init();
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Bluedroid init failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    ret = esp_bluedroid_enable();
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Bluedroid enable failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    // Register GAP callback
    ret = esp_bt_gap_register_callback(esp_bt_gap_cb);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "GAP register callback failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    // Register SPP callback
    ret = esp_spp_register_callback(esp_spp_cb);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "SPP register callback failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    // Initialize SPP
    ret = esp_spp_init(ESP_SPP_MODE_CB);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "SPP init failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    // Set device name
    ret = esp_bt_dev_set_device_name(DEVICE_NAME);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Set device name failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    // Set discoverable and connectable mode
    ret = esp_bt_gap_set_scan_mode(ESP_BT_CONNECTABLE, ESP_BT_GENERAL_DISCOVERABLE);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Set scan mode failed: %s", esp_err_to_name(ret));
        return ret;
    }
    
    ESP_LOGI(TAG, "Bluetooth initialized successfully");
    ESP_LOGI(TAG, "Device name: %s", DEVICE_NAME);
    ESP_LOGI(TAG, "Waiting for connection from Android device...");
    
    return ESP_OK;
}

/*
 * Main application entry point
 */
void app_main(void)
{
    ESP_LOGI(TAG, "===========================================");
    ESP_LOGI(TAG, "ESP32 Bluetooth Buzzer Controller");
    ESP_LOGI(TAG, "ESP-IDF Version: %s", esp_get_idf_version());
    ESP_LOGI(TAG, "===========================================");
    
    // Initialize GPIO for buzzer
    gpio_init_buzzer();
    
    // Test buzzer on startup (optional - comment out if not needed)
    ESP_LOGI(TAG, "Testing buzzer...");
    gpio_set_level(BUZZER_GPIO, 1);
    vTaskDelay(pdMS_TO_TICKS(200));
    gpio_set_level(BUZZER_GPIO, 0);
    ESP_LOGI(TAG, "Buzzer test complete");
    
    // Initialize Bluetooth
    esp_err_t ret = bluetooth_init();
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Bluetooth initialization failed, restarting...");
        vTaskDelay(pdMS_TO_TICKS(3000));
        esp_restart();
    }
    
    ESP_LOGI(TAG, "Ready! Device is discoverable as: %s", DEVICE_NAME);
    ESP_LOGI(TAG, "1. Pair with this device from Android Bluetooth settings");
    ESP_LOGI(TAG, "2. Run Flutter app - it will auto-connect");
    ESP_LOGI(TAG, "3. Touch screen to activate buzzer");
    
    // Main loop (Bluetooth events handled in callbacks)
    while (1) {
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}
