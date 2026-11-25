class ApiEndpoints {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api-prod.uvadrivingcourse.com',
  );

  // Auth
  static const String login = '/api/Auth/login';

  // Pricing
  static const String pricing = '/api/Pricing';
  static String updatePricing(int id) => '/api/Pricing/update/$id';
  static String deletePricing(int id) => '/api/Pricing/delete/$id';

  // Gallery (Only GET list and POST create are supported by backend Swagger)
  static const String galleryPublic = '/api/Gallery';
  static const String galleryAdmin = '/api/Gallery';
  static const String createGallery = '/api/Gallery';

  // Students
  static const String studentsPublic = '/api/Students';
  static const String studentsAdmin = '/api/Students';
  static const String createStudent = '/api/Students';
  static String updateStudent(int id) => '/api/Students/update/$id';
  static String deleteStudent(int id) => '/api/Students/delete/$id';

  // AdminUsers (Supported by backend Swagger)
  static const String adminUsers = '/api/AdminUsers';
  static String updateAdminUser(int id) => '/api/AdminUsers/update/$id';
  static String deleteAdminUser(int id) => '/api/AdminUsers/delete/$id';
}
