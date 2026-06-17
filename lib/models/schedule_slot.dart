class ScheduleSlot {
  ScheduleSlot({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.room = '',
    this.comment = '',
  });

  final String id;
  final String userId;
  String subjectId;
  int weekday;
  String startTime;
  String endTime;
  String room;
  String comment;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'subjectId': subjectId,
        'weekday': weekday,
        'startTime': startTime,
        'endTime': endTime,
        'room': room,
        'comment': comment,
      };

  factory ScheduleSlot.fromMap(Map<String, dynamic> map) => ScheduleSlot(
        id: map['id'] as String,
        userId: map['userId'] as String,
        subjectId: map['subjectId'] as String,
        weekday: map['weekday'] as int,
        startTime: map['startTime'] as String,
        endTime: map['endTime'] as String,
        room: map['room'] as String? ?? '',
        comment: map['comment'] as String? ?? '',
      );
}
