class UserModel {
  final String id;
  final String username;
  final String callId;

  UserModel({required this.id, required this.username, required this.callId});

  Map<dynamic, String> toMap() {
    return {'id': id, 'username': username, 'callId': callId};
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      username: map['username'] as String,
      callId: map['callId'] as String,
    );
  }
  UserModel copyWith({String? id, String? username, String? callId}) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      callId: callId ?? this.callId,
    );
  }
}
