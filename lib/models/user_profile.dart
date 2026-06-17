class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.avatarPath,
    this.institution = '',
    this.groupName = '',
    this.notifyDeadlines = true,
    this.notifyClasses = true,
    this.notifyOverdue = true,
    this.fcmToken,
  });

  final String id;
  String name;
  final String email;
  String? avatarPath;
  String institution;
  String groupName;
  bool notifyDeadlines;
  bool notifyClasses;
  bool notifyOverdue;
  String? fcmToken;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'avatarPath': avatarPath,
        'institution': institution,
        'groupName': groupName,
        'notifyDeadlines': notifyDeadlines,
        'notifyClasses': notifyClasses,
        'notifyOverdue': notifyOverdue,
        'fcmToken': fcmToken,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        avatarPath: map['avatarPath'] as String?,
        institution: map['institution'] as String? ?? '',
        groupName: map['groupName'] as String? ?? '',
        notifyDeadlines: map['notifyDeadlines'] as bool? ?? true,
        notifyClasses: map['notifyClasses'] as bool? ?? true,
        notifyOverdue: map['notifyOverdue'] as bool? ?? true,
        fcmToken: map['fcmToken'] as String?,
      );
}
