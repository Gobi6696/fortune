class AppConstants {
  // App info
  static const String appName = 'ERP Mall';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Enterprise Resource Planning';
  static const String appDescription =
      'Powered by Spring Boot & PostgreSQL';

  // API base URL - update this to your Spring Boot server
  static const String baseUrl = 'http://localhost:8080/api';

  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String dashboardEndpoint = '/dashboard/stats';
  static const String profileEndpoint = '/user/profile';

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String rememberMeKey = 'remember_me';
  static const String themeKey = 'app_theme';

  // User roles
  static const List<String> userRoles = [
    'Administrator',
    'Manager',
    'Sales Executive',
    'Store Manager',
    'Finance Officer',
    'HR Manager',
    'Inventory Controller',
    'Customer Support',
  ];

  // Dashboard metrics
  static const List<String> modules = [
    'Sales',
    'Inventory',
    'Finance',
    'HR',
    'Procurement',
    'CRM',
    'Analytics',
    'Settings',
  ];

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Validation limits
  static const int maxNameLength = 100;
  static const int maxEmailLength = 150;
  static const int maxPasswordLength = 50;
  static const int minPasswordLength = 8;
}
