import 'package:get_it/get_it.dart';
import '../presentation/bloc/membership_bloc.dart';

final getIt = GetIt.instance;

void setupMembershipDependencies() {
  // Register MembershipBloc as a factory (creates new instance each time)
  getIt.registerFactory<MembershipBloc>(() => MembershipBloc());
  
  // Or register as a singleton if you want to keep the same instance
  // getIt.registerLazySingleton<MembershipBloc>(() => MembershipBloc());
}