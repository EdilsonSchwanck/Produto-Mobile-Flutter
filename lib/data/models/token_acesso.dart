import 'package:equatable/equatable.dart';

class TokenAcesso extends Equatable {
  const TokenAcesso({required this.token, required this.expiraEm});

  factory TokenAcesso.fromJson(Map<String, dynamic> json) => TokenAcesso(
    token: json['token'] as String,
    expiraEm: DateTime.parse(json['expiraEm'] as String),
  );

  final String token;
  final DateTime expiraEm;

  bool get expirado => !expiraEm.isAfter(DateTime.now());

  @override
  List<Object?> get props => [token, expiraEm];
}
