import 'package:equatable/equatable.dart';

class AuthToken extends Equatable {
  final String token;
  final DateTime expiryDate;

  const AuthToken({
    required this.token,
    required this.expiryDate,
  });

  bool get isExpired => DateTime.now().isAfter(expiryDate);

  @override
  List<Object> get props => [token, expiryDate];
}
