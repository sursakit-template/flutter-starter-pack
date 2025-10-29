import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

// Features
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class DependencyInjection {
  static Future<void> init() async {
    // Initialize shared preferences
    final sharedPreferences = await SharedPreferences.getInstance();
    
    // Initialize logger
    final logger = Logger();
    
    // Initialize HTTP client
    final httpClient = http.Client();
    
    // Initialize repositories
    final authRepository = AuthRepositoryImpl(
      httpClient: httpClient,
      sharedPreferences: sharedPreferences,
      logger: logger,
    );
    
    // Initialize use cases
    final loginUseCase = LoginUseCase(authRepository);
    
    // Store dependencies for later use
    _dependencies = {
      'authRepository': authRepository,
      'loginUseCase': loginUseCase,
      'logger': logger,
      'sharedPreferences': sharedPreferences,
      'httpClient': httpClient,
    };
  }
  
  static Map<String, dynamic> _dependencies = {};
  
  static T get<T>(String key) {
    return _dependencies[key] as T;
  }
}

class AppProviders {
  static List<ChangeNotifierProvider> get providers => [
    ChangeNotifierProvider<AuthProvider>(
      create: (context) => AuthProvider(
        loginUseCase: DependencyInjection.get<LoginUseCase>('loginUseCase'),
        logger: DependencyInjection.get<Logger>('logger'),
      ),
    ),
  ];
}
