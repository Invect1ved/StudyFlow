import 'package:flutter/material.dart';

class Subject {
  Subject({
    required this.id,
    required this.userId,
    required this.title,
    this.teacher = '',
    this.room = '',
    required this.colorValue,
    this.notes = '',
  });

  final String id;
  final String userId;
  String title;
  String teacher;
  String room;
  int colorValue;
  String notes;

  Color get color => Color(colorValue);

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'teacher': teacher,
        'room': room,
        'colorValue': colorValue,
        'notes': notes,
      };

  factory Subject.fromMap(Map<String, dynamic> map) => Subject(
        id: map['id'] as String,
        userId: map['userId'] as String,
        title: map['title'] as String,
        teacher: map['teacher'] as String? ?? '',
        room: map['room'] as String? ?? '',
        colorValue: map['colorValue'] as int,
        notes: map['notes'] as String? ?? '',
      );
}
