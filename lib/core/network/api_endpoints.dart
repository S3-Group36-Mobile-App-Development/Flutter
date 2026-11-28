class ApiEndpoints {
  //Endpoints AUTH
  static const login = '/api/v1/auth/login';
  static const register = '/api/v1/auth/register';
  static const googleLogin = '/api/v1/auth/google';
  static const refresh = '/api/v1/auth/refresh';
  //Endpoints  Checkin
  static const me = '/api/v1/users/me';
  static const moods = '/api/v1/estados-animo';
  static const cuestionarios = '/api/v1/chequeos';
  static const profile = '/api/v1/usuarios/me';
  static const flashcards = '/api/v1/flashcards';
  static const profileInstitution = '/api/v1/usuarios/me/institucion';
  static const institutions = '/api/v1/instituciones';
  //Endpoints Breathing
  static const getExercices = '/api/v1/respira/ejercicios';
  static String breathingExercice(String id) =>
      '/api/v1/respira/ejercicios/$id';
  //Endpoints Games
  static const uploadSesion = '/api/v1/juegos/sesiones';
  static const sessions = '/api/v1/juegos/sesiones';
  //Endpoints protocols
  static const getAllProtocolos = '/api/v1/protocolos';
  static const createProtocolo = '/api/v1/protocolos';
  static String getProtocolo(String id) => '/api/v1/protocolos/$id';
  static String updateProtocolo(String id) => '/api/v1/protocolos/$id';
  //Endpoints contactos
  static const getContactos = '/api/v1/contactos';
  static const createContacto = '/api/v1/contactos';
  static String updateContacto(String id) => '/api/v1/contactos/$id';
  static String deleteContacto(String id) => '/api/v1/contactos/$id';
  //Endpoints lineas de emergencia
  static const getLineasEmergencia = '/api/v1/apoyo/lineas-emergencia';
  //Endpoints flashcards
  static const getFlashcardCategorias = '/api/v1/flashcards/categorias';
  static const getFlashcardTemas = '/api/v1/flashcards/temas';
  static String getFlashcardTema(String id) => '/api/v1/flashcards/temas/$id';
  //Endpoints telemetria
  static const telemetriaEventos = '/api/v1/telemetria/eventos';
}
