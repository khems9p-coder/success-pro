class Exam {
  const Exam({
    required this.id,
    required this.short,
    required this.name,
    required this.subtitle,
  });

  final String id;
  final String short;
  final String name;
  final String subtitle;
}

const List<Exam> allExams = [
  Exam(id: 'apsc', short: 'APSC', name: 'APSC CCE', subtitle: 'Assam Civil Services'),
  Exam(id: 'adre', short: 'ADRE', name: 'ADRE', subtitle: 'Grade III & IV'),
  Exam(id: 'assam_police', short: 'AP', name: 'Assam Police', subtitle: 'SI & Constable'),
  Exam(id: 'upsc', short: 'UPSC', name: 'UPSC CSE', subtitle: 'Civil Services'),
  Exam(id: 'ssc', short: 'SSC', name: 'SSC', subtitle: 'CGL, CHSL, MTS'),
  Exam(id: 'banking', short: 'BANK', name: 'Banking', subtitle: 'IBPS, SBI'),
  Exam(id: 'railway', short: 'RRB', name: 'Railway', subtitle: 'NTPC, Group D'),
  Exam(id: 'defence', short: 'DEF', name: 'Defence', subtitle: 'NDA, CDS, AFCAT'),
];

Exam? examById(String id) {
  for (final exam in allExams) {
    if (exam.id == id) return exam;
  }
  return null;
}
