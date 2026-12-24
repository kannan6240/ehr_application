// ignore_for_file: non_constant_identifier_names

class User {
  int user_id;
  String user_name;
  String user_email;
  String user_password;

  User(this.user_id, this.user_name, this.user_email, this.user_password);

  factory User.fromJson(Map<String, dynamic> json) => User(
    int.tryParse(json['user_id']?.toString() ?? '') ?? 0,
        json['user_name']?.toString() ?? '',
        json['user_email']?.toString() ?? '',
        json['user_password']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'user_id': user_id.toString(),
        'user_name': user_name,
        'user_email': user_email,
      };
}
