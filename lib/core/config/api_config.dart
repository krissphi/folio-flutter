class ApiConfig {
  // Update this URL based on where you're testing from:
  
  // Option 1: Development on same network (using .test domain)
  // Note: .test domains may not work on mobile devices
  // static const String baseUrl = 'http://folio-cms.test/api/v1';
  
  // Option 2: For Android Emulator
  // Use your computer's IP address (find with 'ipconfig' on Windows)
  // static const String baseUrl = 'http://192.168.x.x/api/v1';
  
  // Option 3: For iOS Simulator  
  // Use your computer's IP address
  // static const String baseUrl = 'http://192.168.x.x/api/v1';
  
  // Option 4: For Real Device (same WiFi network)
  // Use your computer's IP address
  static const String baseUrl = 'http://192.168.0.3:8000/api/v1';
  
  // Health check endpoint
  static const String healthUrl = 'http://folio-cms.test/api/health';
}
