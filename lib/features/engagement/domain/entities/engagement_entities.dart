class HolidayEntity {
  const HolidayEntity({
    required this.uuid,
    required this.title,
    required this.date,
    required this.type,
    this.description,
  });

  final String uuid;
  final String title;
  final String date;
  final String type;
  final String? description;
}

class AnnouncementEntity {
  const AnnouncementEntity({
    required this.uuid,
    required this.title,
    required this.content,
    required this.isPinned,
    this.publishedAt,
    this.authorName,
  });

  final String uuid;
  final String title;
  final String content;
  final bool isPinned;
  final String? publishedAt;
  final String? authorName;
}

class CompanyRuleEntity {
  const CompanyRuleEntity({
    required this.uuid,
    required this.category,
    required this.title,
    required this.content,
    required this.sortOrder,
  });

  final String uuid;
  final String category;
  final String title;
  final String content;
  final int sortOrder;
}

class DirectoryCoworkerEntity {
  const DirectoryCoworkerEntity({
    required this.uuid,
    required this.name,
    required this.role,
    this.employeeCode,
    this.department,
    this.email,
    this.phone,
    this.avatarUrl,
    this.branchName,
  });

  final String uuid;
  final String? employeeCode;
  final String name;
  final String role;
  final String? department;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String? branchName;
}
