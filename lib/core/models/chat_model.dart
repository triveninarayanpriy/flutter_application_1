class ChatModel {
  final String id;
  final List<String> participants;
  final String participantName;
  final String? participantAvatar;
  final String lastMessage;
  final DateTime timestamp;
  final bool isVerifiedMentor;

  ChatModel({
    required this.id,
    required this.participants,
    required this.participantName,
    this.participantAvatar,
    required this.lastMessage,
    required this.timestamp,
    this.isVerifiedMentor = false,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json, String docId) {
    return ChatModel(
      id: docId,
      participants: List<String>.from(json['participants'] as List? ?? []),
      participantName: json['participantName'] as String? ?? 'Unknown',
      participantAvatar: json['participantAvatar'] as String?,
      lastMessage: json['lastMessage'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? (json['timestamp'] as dynamic).toDate() as DateTime
          : DateTime.now(),
      isVerifiedMentor: json['isVerifiedMentor'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'participants': participants,
      'participantName': participantName,
      'participantAvatar': participantAvatar,
      'lastMessage': lastMessage,
      'timestamp': timestamp,
      'isVerifiedMentor': isVerifiedMentor,
    };
  }

  ChatModel copyWith({
    String? id,
    List<String>? participants,
    String? participantName,
    String? participantAvatar,
    String? lastMessage,
    DateTime? timestamp,
    bool? isVerifiedMentor,
  }) {
    return ChatModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      participantName: participantName ?? this.participantName,
      participantAvatar: participantAvatar ?? this.participantAvatar,
      lastMessage: lastMessage ?? this.lastMessage,
      timestamp: timestamp ?? this.timestamp,
      isVerifiedMentor: isVerifiedMentor ?? this.isVerifiedMentor,
    );
  }
}
