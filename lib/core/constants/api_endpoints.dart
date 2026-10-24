class ApiEndpoints {
  static const String baseUrl = 'https://api-prod.uvadrivingcourse.com';

  // Auth
  static const String login = '/api/auth/login';

  // Pricing
  static const String pricing = '/api/pricing';
  static String updatePricing(int id) => '/api/pricing/$id';

  // Gallery
  static const String galleryPublic = '/api/gallery';
  static const String galleryAdmin = '/api/gallery/admin';
  static const String createGallery = '/api/gallery';
  static String updateGallery(int id) => '/api/gallery/$id';
  static String deleteGallery(int id) => '/api/gallery/$id';

  // Students
  static const String studentsPublic = '/api/students';
  static const String studentsAdmin = '/api/students/admin';
  static const String createStudent = '/api/students';
  static String updateStudent(int id) => '/api/students/$id';
  static String deleteStudent(int id) => '/api/students/$id';
}
