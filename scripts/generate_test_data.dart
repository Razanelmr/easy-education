import 'dart:io';
import 'dart:convert';
import 'dart:math';

// Script pour générer des données de test pour l'application Easy Education
// Usage: dart run scripts/generate_test_data.dart

void main() async {
  print('🚀 Génération des données de test pour Easy Education...\n');

  // Créer le dossier de sortie
  final outputDir = Directory('test_data');
  if (!outputDir.existsSync()) {
    outputDir.createSync();
  }

  // Générer les données
  await generateCommunes();
  await generateEstablishments();
  await generateUsers();
  await generateTeachers();
  await generatePedagogicalDocuments();
  await generateAttendanceRecords();
  await generateGrades();
  await generateInspectionReports();

  print('\n✅ Génération terminée ! Les fichiers sont dans le dossier test_data/');
  print('📁 Utilisez ces fichiers pour importer les données dans Firebase.');
}

Future<void> generateCommunes() async {
  print('📍 Génération des communes...');
  
  final communes = [
    {
      'id': 'commune_001',
      'name': 'الجزائر الوسطى',
      'wilaya': 'الجزائر',
      'code': '16001',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'commune_002',
      'name': 'باب الوادي',
      'wilaya': 'الجزائر',
      'code': '16002',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'commune_003',
      'name': 'الحراش',
      'wilaya': 'الجزائر',
      'code': '16003',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'commune_004',
      'name': 'وهران',
      'wilaya': 'وهران',
      'code': '31001',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'commune_005',
      'name': 'قسنطينة',
      'wilaya': 'قسنطينة',
      'code': '25001',
      'createdAt': DateTime.now().toIso8601String(),
    },
  ];

  await _writeJsonFile('communes.json', communes);
  print('   ✓ ${communes.length} communes générées');
}

Future<void> generateEstablishments() async {
  print('🏫 Génération des établissements...');
  
  final establishments = [
    {
      'id': 'establishment_001',
      'name': 'مدرسة النور الابتدائية',
      'type': 'primary',
      'commune': 'commune_001',
      'address': 'حي النور، الجزائر الوسطى',
      'phone': '021123456',
      'email': 'nour.primary@education.dz',
      'directorId': 'director_001',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'establishment_002',
      'name': 'مدرسة الأمل الابتدائية',
      'type': 'primary',
      'commune': 'commune_002',
      'address': 'شارع الاستقلال، باب الوادي',
      'phone': '021234567',
      'email': 'amal.primary@education.dz',
      'directorId': 'director_002',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'establishment_003',
      'name': 'مدرسة المستقبل الابتدائية',
      'type': 'primary',
      'commune': 'commune_003',
      'address': 'حي السلام، الحراش',
      'phone': '021345678',
      'email': 'mustaqbal.primary@education.dz',
      'directorId': 'director_003',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'establishment_004',
      'name': 'مدرسة الفجر الابتدائية',
      'type': 'primary',
      'commune': 'commune_004',
      'address': 'حي الصباح، وهران',
      'phone': '041123456',
      'email': 'fajr.primary@education.dz',
      'directorId': 'director_004',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'establishment_005',
      'name': 'مدرسة العلم الابتدائية',
      'type': 'primary',
      'commune': 'commune_005',
      'address': 'شارع العلم، قسنطينة',
      'phone': '031123456',
      'email': 'ilm.primary@education.dz',
      'directorId': 'director_005',
      'createdAt': DateTime.now().toIso8601String(),
    },
  ];

  await _writeJsonFile('establishments.json', establishments);
  print('   ✓ ${establishments.length} établissements générés');
}

Future<void> generateUsers() async {
  print('👥 Génération des utilisateurs...');
  
  final users = [
    // Administrateurs
    {
      'id': 'admin_001',
      'email': 'admin@education.dz',
      'fullName': 'أحمد بن محمد الإداري',
      'role': 'admin',
      'employeeNumber': 'ADM001',
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    
    // Directeurs
    {
      'id': 'director_001',
      'email': 'director1@education.dz',
      'fullName': 'فاطمة بنت علي المديرة',
      'role': 'director',
      'employeeNumber': 'DIR001',
      'establishmentId': 'establishment_001',
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'director_002',
      'email': 'director2@education.dz',
      'fullName': 'محمد الأمين المدير',
      'role': 'director',
      'employeeNumber': 'DIR002',
      'establishmentId': 'establishment_002',
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'director_003',
      'email': 'director3@education.dz',
      'fullName': 'خديجة بنت عمر المديرة',
      'role': 'director',
      'employeeNumber': 'DIR003',
      'establishmentId': 'establishment_003',
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'director_004',
      'email': 'director4@education.dz',
      'fullName': 'عبد الرحمن المدير',
      'role': 'director',
      'employeeNumber': 'DIR004',
      'establishmentId': 'establishment_004',
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'director_005',
      'email': 'director5@education.dz',
      'fullName': 'زينب بنت حسن المديرة',
      'role': 'director',
      'employeeNumber': 'DIR005',
      'establishmentId': 'establishment_005',
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    
    // Inspecteurs
    {
      'id': 'inspector_001',
      'email': 'inspector1@education.dz',
      'fullName': 'عبد الله بن أحمد المفتش',
      'role': 'inspector',
      'employeeNumber': 'INS001',
      'communes': ['commune_001', 'commune_002'],
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'inspector_002',
      'email': 'inspector2@education.dz',
      'fullName': 'أمينة بنت محمد المفتشة',
      'role': 'inspector',
      'employeeNumber': 'INS002',
      'communes': ['commune_003', 'commune_004'],
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': 'inspector_003',
      'email': 'inspector3@education.dz',
      'fullName': 'يوسف بن عمر المفتش',
      'role': 'inspector',
      'employeeNumber': 'INS003',
      'communes': ['commune_005'],
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
  ];

  await _writeJsonFile('users.json', users);
  print('   ✓ ${users.length} utilisateurs générés');
}

Future<void> generateTeachers() async {
  print('👨‍🏫 Génération des enseignants...');
  
  final teacherNames = [
    'أحمد محمد علي', 'فاطمة الزهراء بنت حسن', 'محمد الأمين بن عبد الله',
    'خديجة بنت عمر', 'عبد الرحمن بن أحمد', 'زينب بنت محمد',
    'يوسف بن علي', 'مريم بنت عبد الله', 'حسن بن محمد',
    'عائشة بنت أحمد', 'عمر بن يوسف', 'سعاد بنت حسن',
    'إبراهيم بن عمر', 'نادية بنت علي', 'سليم بن محمد',
    'هدى بنت عبد الله', 'كريم بن أحمد', 'سلمى بنت يوسف',
    'طارق بن حسن', 'ليلى بنت عمر'
  ];

  final subjects = [
    'اللغة العربية', 'الرياضيات', 'العلوم الطبيعية', 'التاريخ والجغرافيا',
    'التربية الإسلامية', 'اللغة الفرنسية', 'التربية البدنية', 'التربية الفنية',
    'التربية الموسيقية', 'الإعلام الآلي'
  ];

  final grades = ['أستاذ مساعد', 'أستاذ محاضر', 'أستاذ رئيسي'];
  final categories = ['صنف أ', 'صنف ب', 'صنف ج'];
  final establishments = [
    'establishment_001', 'establishment_002', 'establishment_003',
    'establishment_004', 'establishment_005'
  ];
  final communes = [
    'commune_001', 'commune_002', 'commune_003',
    'commune_004', 'commune_005'
  ];

  final teachers = <Map<String, dynamic>>[];
  final users = <Map<String, dynamic>>[];

  for (int i = 0; i < teacherNames.length; i++) {
    final teacherId = 'teacher_${(i + 1).toString().padLeft(3, '0')}';
    final establishmentId = establishments[i % establishments.length];
    final commune = communes[i % communes.length];
    
    // Données utilisateur
    users.add({
      'id': teacherId,
      'email': 'teacher${i + 1}@education.dz',
      'fullName': teacherNames[i],
      'role': 'teacher',
      'employeeNumber': 'TCH${(i + 1).toString().padLeft(3, '0')}',
      'establishmentId': establishmentId,
      'commune': commune,
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    });

    // Données enseignant
    teachers.add({
      'id': teacherId,
      'fullName': teacherNames[i],
      'employeeNumber': 'TCH${(i + 1).toString().padLeft(3, '0')}',
      'subject': subjects[i % subjects.length],
      'grade': grades[i % grades.length],
      'category': categories[i % categories.length],
      'establishmentId': establishmentId,
      'establishmentName': _getEstablishmentName(establishmentId),
      'commune': commune,
      'phone': '0${Random().nextInt(9) + 1}${Random().nextInt(90000000) + 10000000}',
      'email': 'teacher${i + 1}@education.dz',
      'dateOfBirth': DateTime(1980 + Random().nextInt(20), Random().nextInt(12) + 1, Random().nextInt(28) + 1).toIso8601String(),
      'hireDate': DateTime(2010 + Random().nextInt(10), Random().nextInt(12) + 1, Random().nextInt(28) + 1).toIso8601String(),
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  await _writeJsonFile('teachers.json', teachers);
  await _writeJsonFile('teacher_users.json', users);
  print('   ✓ ${teachers.length} enseignants générés');
}

Future<void> generatePedagogicalDocuments() async {
  print('📚 Génération des documents pédagogiques...');
  
  final documentTypes = [
    'دفتر اليومية', 'مذكرة بيداغوجية', 'تحضير الدرس', 'تقييم الطلاب',
    'برنامج سنوي', 'توزيع شهري', 'ورقة عمل', 'امتحان'
  ];

  final documents = <Map<String, dynamic>>[];

  for (int teacherIndex = 1; teacherIndex <= 20; teacherIndex++) {
    final teacherId = 'teacher_${teacherIndex.toString().padLeft(3, '0')}';
    
    // Générer 3-5 documents par enseignant
    final docCount = 3 + Random().nextInt(3);
    
    for (int docIndex = 0; docIndex < docCount; docIndex++) {
      final documentId = 'doc_${teacherId}_${docIndex + 1}';
      final type = documentTypes[Random().nextInt(documentTypes.length)];
      
      documents.add({
        'id': documentId,
        'teacherId': teacherId,
        'title': '$type - ${_getRandomSubject()}',
        'type': type,
        'content': _generateDocumentContent(type),
        'filePaths': _generateFilePaths(documentId),
        'tags': _generateTags(),
        'isPublic': Random().nextBool(),
        'createdAt': _getRandomDate().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  await _writeJsonFile('pedagogical_documents.json', documents);
  print('   ✓ ${documents.length} documents pédagogiques générés');
}

Future<void> generateAttendanceRecords() async {
  print('📋 Génération des registres de présence...');
  
  final classes = ['السنة الأولى', 'السنة الثانية', 'السنة الثالثة', 'السنة الرابعة', 'السنة الخامسة'];
  final attendance = <Map<String, dynamic>>[];

  for (int teacherIndex = 1; teacherIndex <= 20; teacherIndex++) {
    final teacherId = 'teacher_${teacherIndex.toString().padLeft(3, '0')}';
    
    // Générer 10 registres de présence par enseignant
    for (int i = 0; i < 10; i++) {
      final attendanceId = 'att_${teacherId}_${i + 1}';
      final className = classes[Random().nextInt(classes.length)];
      
      attendance.add({
        'id': attendanceId,
        'teacherId': teacherId,
        'className': className,
        'subject': _getRandomSubject(),
        'date': _getRandomDate().toIso8601String(),
        'students': _generateStudentAttendance(),
        'totalStudents': 25 + Random().nextInt(10),
        'presentStudents': 20 + Random().nextInt(10),
        'absentStudents': Random().nextInt(5),
        'notes': _generateAttendanceNotes(),
        'createdAt': _getRandomDate().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  await _writeJsonFile('attendance.json', attendance);
  print('   ✓ ${attendance.length} registres de présence générés');
}

Future<void> generateGrades() async {
  print('📊 Génération des notes...');
  
  final evaluationTypes = ['فرض', 'اختبار', 'تقييم مستمر', 'مشروع', 'عرض شفهي'];
  final grades = <Map<String, dynamic>>[];

  for (int teacherIndex = 1; teacherIndex <= 20; teacherIndex++) {
    final teacherId = 'teacher_${teacherIndex.toString().padLeft(3, '0')}';
    
    // Générer 5 feuilles de notes par enseignant
    for (int i = 0; i < 5; i++) {
      final gradeId = 'grade_${teacherId}_${i + 1}';
      
      grades.add({
        'id': gradeId,
        'teacherId': teacherId,
        'className': 'السنة ${Random().nextInt(5) + 1}',
        'subject': _getRandomSubject(),
        'evaluationType': evaluationTypes[Random().nextInt(evaluationTypes.length)],
        'evaluationDate': _getRandomDate().toIso8601String(),
        'studentGrades': _generateStudentGrades(),
        'maxScore': 20,
        'averageScore': 12.5 + Random().nextDouble() * 5,
        'notes': 'تقييم الطلاب في ${evaluationTypes[Random().nextInt(evaluationTypes.length)]}',
        'createdAt': _getRandomDate().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  await _writeJsonFile('grades.json', grades);
  print('   ✓ ${grades.length} feuilles de notes générées');
}

Future<void> generateInspectionReports() async {
  print('📝 Génération des rapports d\'inspection...');
  
  final reportTypes = ['تفتيش بيداغوجي', 'تفتيش إداري', 'زيارة توجيهية', 'متابعة'];
  final reports = <Map<String, dynamic>>[];

  // Générer des rapports pour quelques enseignants
  for (int teacherIndex = 1; teacherIndex <= 10; teacherIndex++) {
    final teacherId = 'teacher_${teacherIndex.toString().padLeft(3, '0')}';
    final inspectorId = 'inspector_${(teacherIndex % 3) + 1}'.padLeft(3, '0');
    
    final reportId = 'report_${teacherId}_001';
    
    reports.add({
      'id': reportId,
      'teacherId': teacherId,
      'inspectorId': inspectorId,
      'type': reportTypes[Random().nextInt(reportTypes.length)],
      'title': 'تقرير تفتيش للأستاذ ${_getTeacherName(teacherIndex)}',
      'visitDate': _getRandomDate().toIso8601String(),
      'duration': '${Random().nextInt(3) + 1} ساعات',
      'classObserved': 'السنة ${Random().nextInt(5) + 1}',
      'subjectObserved': _getRandomSubject(),
      'strengths': _generateStrengths(),
      'weaknesses': _generateWeaknesses(),
      'recommendations': _generateRecommendations(),
      'overallRating': Random().nextInt(5) + 1,
      'followUpRequired': Random().nextBool(),
      'nextVisitDate': DateTime.now().add(Duration(days: 30 + Random().nextInt(60))).toIso8601String(),
      'attachments': _generateReportAttachments(reportId),
      'status': 'completed',
      'createdAt': _getRandomDate().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  await _writeJsonFile('inspection_reports.json', reports);
  print('   ✓ ${reports.length} rapports d\'inspection générés');
}

// Fonctions utilitaires

String _getEstablishmentName(String establishmentId) {
  final names = {
    'establishment_001': 'مدرسة النور الابتدائية',
    'establishment_002': 'مدرسة الأمل الابتدائية',
    'establishment_003': 'مدرسة المستقبل الابتدائية',
    'establishment_004': 'مدرسة الفجر الابتدائية',
    'establishment_005': 'مدرسة العلم الابتدائية',
  };
  return names[establishmentId] ?? 'مدرسة غير معروفة';
}

String _getRandomSubject() {
  final subjects = [
    'اللغة العربية', 'الرياضيات', 'العلوم الطبيعية', 'التاريخ والجغرافيا',
    'التربية الإسلامية', 'اللغة الفرنسية', 'التربية البدنية', 'التربية الفنية'
  ];
  return subjects[Random().nextInt(subjects.length)];
}

String _getTeacherName(int index) {
  final names = [
    'أحمد محمد علي', 'فاطمة الزهراء بنت حسن', 'محمد الأمين بن عبد الله',
    'خديجة بنت عمر', 'عبد الرحمن بن أحمد', 'زينب بنت محمد',
    'يوسف بن علي', 'مريم بنت عبد الله', 'حسن بن محمد',
    'عائشة بنت أحمد'
  ];
  return names[(index - 1) % names.length];
}

DateTime _getRandomDate() {
  final now = DateTime.now();
  final daysBack = Random().nextInt(365);
  return now.subtract(Duration(days: daysBack));
}

String _generateDocumentContent(String type) {
  final contents = {
    'دفتر اليومية': 'تسجيل الأنشطة اليومية والدروس المقدمة للطلاب مع ملاحظات حول التقدم والصعوبات.',
    'مذكرة بيداغوجية': 'تحضير مفصل للدرس يتضمن الأهداف والوسائل والطرق المستخدمة.',
    'تحضير الدرس': 'خطة تفصيلية لتقديم الدرس مع الأنشطة والتقييم.',
    'تقييم الطلاب': 'تقييم شامل لأداء الطلاب ومستوى تحصيلهم الدراسي.',
    'برنامج سنوي': 'توزيع المنهج على مدار السنة الدراسية.',
    'توزيع شهري': 'تفصيل الدروس والأنشطة لكل شهر.',
    'ورقة عمل': 'تمارين وأنشطة للطلاب لتعزيز التعلم.',
    'امتحان': 'أسئلة تقييمية لقياس مستوى الطلاب.',
  };
  return contents[type] ?? 'محتوى الوثيقة';
}

List<String> _generateFilePaths(String documentId) {
  final paths = <String>[];
  final fileCount = 1 + Random().nextInt(3);
  
  for (int i = 0; i < fileCount; i++) {
    paths.add('pedagogical_documents/$documentId/file_${i + 1}.pdf');
  }
  
  return paths;
}

List<String> _generateTags() {
  final allTags = ['مهم', 'عاجل', 'مراجعة', 'جديد', 'محدث', 'مكتمل'];
  final tagCount = 1 + Random().nextInt(3);
  final tags = <String>[];
  
  for (int i = 0; i < tagCount; i++) {
    final tag = allTags[Random().nextInt(allTags.length)];
    if (!tags.contains(tag)) {
      tags.add(tag);
    }
  }
  
  return tags;
}

List<Map<String, dynamic>> _generateStudentAttendance() {
  final students = <Map<String, dynamic>>[];
  final studentCount = 25 + Random().nextInt(10);
  
  for (int i = 0; i < studentCount; i++) {
    students.add({
      'id': 'student_${i + 1}',
      'name': 'الطالب ${i + 1}',
      'isPresent': Random().nextDouble() > 0.1, // 90% حضور
      'arrivalTime': Random().nextBool() ? '08:00' : null,
      'notes': Random().nextBool() ? 'ملاحظة خاصة' : null,
    });
  }
  
  return students;
}

String _generateAttendanceNotes() {
  final notes = [
    'حضور جيد من الطلاب',
    'غياب بعض الطلاب بسبب المرض',
    'جميع الطلاب حاضرون',
    'تأخر بعض الطلاب',
    'حضور ممتاز'
  ];
  return notes[Random().nextInt(notes.length)];
}

List<Map<String, dynamic>> _generateStudentGrades() {
  final students = <Map<String, dynamic>>[];
  final studentCount = 25 + Random().nextInt(10);
  
  for (int i = 0; i < studentCount; i++) {
    final score = 5 + Random().nextDouble() * 15; // نقاط من 5 إلى 20
    students.add({
      'studentId': 'student_${i + 1}',
      'studentName': 'الطالب ${i + 1}',
      'score': double.parse(score.toStringAsFixed(2)),
      'maxScore': 20,
      'grade': _getGradeLetter(score),
      'notes': Random().nextBool() ? 'أداء جيد' : null,
    });
  }
  
  return students;
}

String _getGradeLetter(double score) {
  if (score >= 16) return 'ممتاز';
  if (score >= 14) return 'جيد جداً';
  if (score >= 12) return 'جيد';
  if (score >= 10) return 'مقبول';
  return 'ضعيف';
}

List<String> _generateStrengths() {
  final strengths = [
    'إتقان المادة العلمية',
    'استخدام طرق تدريس متنوعة',
    'تفاعل جيد مع الطلاب',
    'إدارة فعالة للصف',
    'استخدام الوسائل التعليمية',
    'تحضير جيد للدروس'
  ];
  
  final result = <String>[];
  final count = 2 + Random().nextInt(3);
  
  for (int i = 0; i < count; i++) {
    final strength = strengths[Random().nextInt(strengths.length)];
    if (!result.contains(strength)) {
      result.add(strength);
    }
  }
  
  return result;
}

List<String> _generateWeaknesses() {
  final weaknesses = [
    'الحاجة لتنويع أساليب التقييم',
    'تحسين إدارة الوقت',
    'زيادة التفاعل مع الطلاب الضعاف',
    'استخدام أكثر للتكنولوجيا',
    'تطوير مهارات التواصل'
  ];
  
  final result = <String>[];
  final count = 1 + Random().nextInt(2);
  
  for (int i = 0; i < count; i++) {
    final weakness = weaknesses[Random().nextInt(weaknesses.length)];
    if (!result.contains(weakness)) {
      result.add(weakness);
    }
  }
  
  return result;
}

List<String> _generateRecommendations() {
  final recommendations = [
    'حضور دورات تدريبية في طرق التدريس الحديثة',
    'تطوير مهارات استخدام التكنولوجيا في التعليم',
    'تنويع أساليب التقييم والتقويم',
    'زيادة الأنشطة التفاعلية في الصف',
    'تحسين التواصل مع أولياء الأمور'
  ];
  
  final result = <String>[];
  final count = 2 + Random().nextInt(2);
  
  for (int i = 0; i < count; i++) {
    final recommendation = recommendations[Random().nextInt(recommendations.length)];
    if (!result.contains(recommendation)) {
      result.add(recommendation);
    }
  }
  
  return result;
}

List<String> _generateReportAttachments(String reportId) {
  final attachments = <String>[];
  final attachmentCount = Random().nextInt(3);
  
  for (int i = 0; i < attachmentCount; i++) {
    attachments.add('inspection_reports/$reportId/attachment_${i + 1}.pdf');
  }
  
  return attachments;
}

Future<void> _writeJsonFile(String filename, List<Map<String, dynamic>> data) async {
  final file = File('test_data/$filename');
  final jsonString = const JsonEncoder.withIndent('  ').convert(data);
  await file.writeAsString(jsonString);
}
