class GuideText {
  const GuideText(this.en, this.asm);
  final String en;
  final String asm;
}

class GuideExam {
  const GuideExam({
    required this.id,
    required this.name,
    required this.conductedBy,
    required this.summary,
    required this.whoFor,
    required this.jobs,
    required this.syllabus,
    required this.frequency,
    required this.salary,
    required this.perks,
    required this.approach,
    required this.weekPlan,
  });
  final String id;
  final String name;
  final String conductedBy;
  final GuideText summary;
  final GuideText whoFor;
  final List<GuideText> jobs;
  final List<GuideText> syllabus;
  final GuideText frequency;
  final GuideText salary;
  final List<GuideText> perks;
  final List<GuideText> approach;
  final List<GuideText> weekPlan;
}

const List<GuideText> generalRoadmap = [
  GuideText(
    'Pick one exam and read its latest notification on the official website.',
    'এটা পৰীক্ষা বাছি লওক আৰু চৰকাৰী ৱেবছাইটত শেহতীয়া বিজ্ঞপ্তি পঢ়ক।',
  ),
  GuideText(
    'Download the syllabus and turn every topic into a checklist.',
    'পাঠ্যক্ৰম ডাউনল\'ড কৰক আৰু প্ৰতিটো বিষয় এটা পৰীক্ষা-তালিকাত লিখক।',
  ),
  GuideText(
    'Study daily: 2 hours of new topics, 30 minutes of current affairs, 30 minutes of revision.',
    'প্ৰতিদিনে পঢ়ক: ২ ঘণ্টা নতুন বিষয়, ৩০ মিনিট চলতি ঘটনা, ৩০ মিনিট পুনৰালোচনা।',
  ),
  GuideText(
    'Take a mock test every week and check weak topics in the Progress tab.',
    'প্ৰতি সপ্তাহে এটা মক টেষ্ট দিয়ক আৰু প্ৰগতি পৃষ্ঠাত দুৰ্বল বিষয় চাওক।',
  ),
  GuideText(
    'Keep documents ready: certificates, photo, signature and ID proof.',
    'নথিপত্ৰ সাজু ৰাখক: প্ৰমাণপত্ৰ, ফটো, স্বাক্ষৰ আৰু পৰিচয়পত্ৰ।',
  ),
  GuideText(
    'Apply before the deadline, keep the admit card safe, and reach the centre early.',
    'শেষ তাৰিখৰ আগতে আবেদন কৰক, প্ৰৱেশপত্ৰ যত্নেৰে ৰাখক আৰু আগতে কেন্দ্ৰত উপস্থিত হওক।',
  ),
];

const List<GuideExam> guideExams = [
  GuideExam(
    id: 'apsc',
    name: 'APSC CCE (State Civil Service)',
    conductedBy: 'Assam Public Service Commission (APSC)',
    summary: GuideText(
      'Assam\'s top state civil service exam. It selects officers who run districts and government departments.',
      'অসমৰ শীৰ্ষ ৰাজ্যিক চিভিল সেৱা পৰীক্ষা। জিলা আৰু চৰকাৰী বিভাগ চলোৱা আধিকাৰিক বাছনি কৰে।',
    ),
    whoFor: GuideText(
      'Graduates. Check the notification for age limits and other conditions.',
      'স্নাতক। বয়সৰ সীমা আৰু অন্য চৰ্তৰ বাবে বিজ্ঞপ্তি চাওক।',
    ),
    jobs: [
      GuideText(
        'Administrative officers in districts and state departments.',
        'জিলা আৰু ৰাজ্যিক বিভাগৰ প্ৰশাসনিক আধিকাৰিক।',
      ),
      GuideText(
        'Your posting depends on the service you are selected for.',
        'আপোনাৰ পদায়ন নিৰ্ভৰ কৰে আপুনি কোন সেৱাত বাছনি হয় তাৰ ওপৰত।',
      ),
    ],
    syllabus: [
      GuideText(
        'Prelims (objective, 400 marks): General Studies I and CSAT (General Studies II). Wrong answers lose 0.25 marks.',
        'প্ৰাথমিক (বস্তুনিষ্ঠ, ৪০০ নম্বৰ): সাধাৰণ জ্ঞান I আৰু CSAT। ভুল উত্তৰত ০.২৫ নম্বৰ কাটে।',
      ),
      GuideText(
        'Mains (descriptive): six papers of 250 marks each, including Paper 6 on General Studies of Assam.',
        'মুখ্য (বিবৰণাত্মক): ছয়খন পত্ৰ, প্ৰতিখনত ২৫০ নম্বৰ, ইয়াত অসমৰ সাধাৰণ জ্ঞান পত্ৰ ৬ও আছে।',
      ),
      GuideText(
        'Interview: 180 marks. Final merit = Mains marks + Interview marks.',
        'সাক্ষাৎকাৰ: ১৮০ নম্বৰ। শেষ মেৰিট = মুখ্য নম্বৰ + সাক্ষাৎকাৰ নম্বৰ।',
      ),
    ],
    frequency: GuideText(
      'Usually once a year, depending on vacancies. The 2026 Prelims was held on 5 July.',
      'সাধাৰণতে বছৰি এবাৰ, শূন্য পদৰ ওপৰত নিৰ্ভৰ কৰি। ২০২৬ৰ প্ৰাথমিক পৰীক্ষা ৫ জুলাইত হৈছিল।',
    ),
    salary: GuideText(
      'Set by the pay scale of the post you get, plus allowances. Check the notification for the exact scale.',
      'আপুনি পোৱা পদৰ বেতন মান আৰু ভাতাৰ ওপৰত নিৰ্ভৰ কৰে। সঠিক বেতন মানৰ বাবে বিজ্ঞপ্তি চাওক।',
    ),
    perks: [
      GuideText('Official accommodation in many postings.', 'বহু পদত চৰকাৰী আবাসৰ সুবিধা।'),
      GuideText('Official transport and allowances where the post provides them.', 'পদে দিলে চৰকাৰী যানবাহন আৰু ভাতা।'),
      GuideText('Job security and pension.', 'চাকৰিৰ নিশ্চয়তা আৰু পেনশন।'),
    ],
    approach: [
      GuideText('Start with NCERT basics: history, geography, polity, economy and science.', 'NCERTৰ মূল কথাৰ পৰা আৰম্ভ কৰক: ইতিহাস, ভূগোল, ৰাজনীতি, অৰ্থনীতি, বিজ্ঞান।'),
      GuideText('Then study Assam-specific topics: Assam history, economy and state schemes.', 'তাৰ পিছত অসম-সম্পৰ্কীয় বিষয়: অসমৰ ইতিহাস, অৰ্থনীতি আৰু ৰাজ্যিক যোজনা।'),
      GuideText('Practise CSAT maths and reasoning every day.', 'প্ৰতিদিনে CSATৰ গণিত আৰু যুক্তি অনুশীলন কৰক।'),
      GuideText('For Mains, practise handwritten answers within the time limit.', 'মুখ্যৰ বাবে সময় বান্ধি হাতেৰে উত্তৰ লিখি অনুশীলন কৰক।'),
    ],
    weekPlan: [
      GuideText('Weeks 1–4: NCERT basics in all subjects.', '১–৪ সপ্তাহ: সকলো বিষয়ৰ NCERT মূল কথা।'),
      GuideText('Weeks 5–8: Assam history, polity and economy.', '৫–৮ সপ্তাহ: অসমৰ ইতিহাস, ৰাজনীতি আৰু অৰ্থনীতি।'),
      GuideText('Weeks 9–12: CSAT practice and current affairs notes.', '৯–১২ সপ্তাহ: CSAT অনুশীলন আৰু চলতি ঘটনাৰ টোকা।'),
      GuideText('Week 13 onward: full mock tests and two Mains answers a day.', '১৩ সপ্তাহৰ পৰা: সম্পূৰ্ণ মক টেষ্ট আৰু প্ৰতিদিনে দুটা মুখ্য উত্তৰ।'),
    ],
  ),
  GuideExam(
    id: 'adre',
    name: 'ADRE Grade III and IV',
    conductedBy: 'State Level Recruitment Commission (SLRC), Assam',
    summary: GuideText(
      'Recruitment for Class III and Class IV government posts across Assam\'s departments.',
      'অসমৰ বিভাগসমূহত শ্ৰেণী III আৰু শ্ৰেণী IV চৰকাৰী পদৰ নিয়োগ।',
    ),
    whoFor: GuideText(
      'Qualifications vary by post. Grade IV usually needs Class 8; Grade III needs more. Check the notification.',
      'যোগ্যতা পদ অনুসৰি সলনি হয়। শ্ৰেণী IV সাধাৰণতে ক্লাছ ৮; শ্ৰেণী III ত বেছি লাগে। বিজ্ঞপ্তি চাওক।',
    ),
    jobs: [
      GuideText('Grade III: clerical, technical and specialist posts.', 'শ্ৰেণী III: কেৰাণী, কাৰিকৰী আৰু বিশেষজ্ঞ পদ।'),
      GuideText('Grade IV: attendant and support posts.', 'শ্ৰেণী IV: সহায়ক আৰু সেৱা পদ।'),
    ],
    syllabus: [
      GuideText(
        'Offline MCQ exam. Wrong answers lose 0.25 marks.',
        'অফলাইন MCQ পৰীক্ষা। ভুল উত্তৰত ০.২৫ নম্বৰ কাটে।',
      ),
      GuideText(
        'Grade III: English, general maths, reading comprehension and general knowledge.',
        'শ্ৰেণী III: ইংৰাজী, সাধাৰণ গণিত, পঠন-বোধ আৰু সাধাৰণ জ্ঞান।',
      ),
      GuideText(
        'Grade IV: Class 8 level general knowledge and maths, with Assam history and geography.',
        'শ্ৰেণী IV: ক্লাছ ৮ স্তৰৰ সাধাৰণ জ্ঞান আৰু গণিত, অসমৰ ইতিহাস আৰু ভূগোলসহ।',
      ),
    ],
    frequency: GuideText(
      'Irregular: a big drive every few years. Check the SLRC site for the latest notice.',
      'অনিয়মীয়া: কেইবছৰমান অন্তৰে এটা বৃহৎ নিয়োগ। শেহতীয়া বিজ্ঞপ্তিৰ বাবে SLRC ৱেবছাইট চাওক।',
    ),
    salary: GuideText(
      'Reported pay scale is about Rs 14,000 to Rs 60,500, though sources differ. Confirm in the notification.',
      'প্ৰতিবেদন অনুসৰি বেতন মান প্ৰায় ১৪,০০০ ৰ পৰা ৬০,৫০০ টকা, যদিও উৎসসমূহত পাৰ্থক্য আছে। বিজ্ঞপ্তিত নিশ্চিত কৰক।',
    ),
    perks: [
      GuideText('Dearness Allowance, House Rent Allowance and Medical Allowance.', 'মহঁগাতা ভাতা, ঘৰভাড়া ভাতা আৰু চিকিৎসা ভাতা।'),
      GuideText('Pension scheme (NPS) and job security.', 'পেনশন যোজনা (NPS) আৰু চাকৰিৰ নিশ্চয়তা।'),
    ],
    approach: [
      GuideText('Grade IV is mostly basic general knowledge and maths.', 'শ্ৰেণী IV মূলতঃ মূল সাধাৰণ জ্ঞান আৰু গণিত।'),
      GuideText('Grade III adds English and reasoning.', 'শ্ৰেণী III ত ইংৰাজী আৰু যুক্তি যোগ হয়।'),
      GuideText('Assam GK carries many marks, so revise it well.', 'অসমৰ সাধাৰণ জ্ঞানত বহু নম্বৰ, ভালকৈ পুনৰালোচনা কৰক।'),
      GuideText('Solve previous-year papers to learn timing.', 'সময় শিকিবলৈ পূৰ্বৱৰ্তী বছৰৰ প্ৰশ্নপত্ৰ সমাধান কৰক।'),
    ],
    weekPlan: [
      GuideText('Weeks 1–3: maths basics and English grammar.', '১–৩ সপ্তাহ: গণিতৰ মূল কথা আৰু ইংৰাজী ব্যাকৰণ।'),
      GuideText('Weeks 4–6: Assam GK, history and geography.', '৪–৬ সপ্তাহ: অসমৰ সাধাৰণ জ্ঞান, ইতিহাস আৰু ভূগোল।'),
      GuideText('Weeks 7–8: reasoning and current affairs.', '৭–৮ সপ্তাহ: যুক্তি আৰু চলতি ঘটনা।'),
      GuideText('Week 9 onward: weekly mock tests and previous papers.', '৯ সপ্তাহৰ পৰা: প্ৰতি সপ্তাহে মক টেষ্ট আৰু পূৰ্বৱৰ্তী প্ৰশ্নপত্ৰ।'),
    ],
  ),
  GuideExam(
    id: 'police',
    name: 'Assam Police (Constable and SI)',
    conductedBy: 'State Level Police Recruitment Board (SLPRB), Assam',
    summary: GuideText(
      'Recruitment for Constable and Sub-Inspector (SI) posts in Assam Police.',
      'অসম পুলিচত কনষ্টেবল আৰু উপ-পৰিদৰ্শক (SI) পদৰ নিয়োগ।',
    ),
    whoFor: GuideText(
      'Check the notification for education, height, chest and age standards.',
      'শিক্ষাগত যোগ্যতা, উচ্চতা, বুকুৰ মাপ আৰু বয়সৰ মানৰ বাবে বিজ্ঞপ্তি চাওক।',
    ),
    jobs: [
      GuideText('Constable: patrolling, law and order and station duties.', 'কনষ্টেবল: টহল, আইন-শৃংখলা আৰু থানাৰ কাম।'),
      GuideText('SI: leads a police station or an investigation team.', 'SI: থানা বা অনুসন্ধান দলৰ নেতৃত্ব।'),
    ],
    syllabus: [
      GuideText(
        'Constable: physical measurement and physical efficiency tests, then a written test of 100 MCQs for 50 marks.',
        'কনষ্টেবল: শাৰীৰিক মাপ আৰু শাৰীৰিক দক্ষতা পৰীক্ষা, তাৰ পিছত ১০০ MCQৰ লিখিত পৰীক্ষা (৫০ নম্বৰ)।',
      ),
      GuideText(
        'SI: physical stages, written exam, interview and document verification.',
        'SI: শাৰীৰিক পৰ্যায়, লিখিত পৰীক্ষা, সাক্ষাৎকাৰ আৰু নথি যাচনি।',
      ),
    ],
    frequency: GuideText(
      'Depends on vacancies. Recent notices were reported at 1715 Constable posts and 102 SI posts.',
      'শূন্য পদৰ ওপৰত নিৰ্ভৰ কৰে। শেহতীয়া বিজ্ঞপ্তিত কনষ্টেবল ১৭১৫ আৰু SI ১০২ টা পদৰ কথা প্ৰতিবেদিত হৈছে।',
    ),
    salary: GuideText(
      'Constable pay is reported as Rs 14,000 to Rs 60,500. SI pay includes allowances on top of basic pay.',
      'কনষ্টেবলৰ বেতন প্ৰতিবেদন অনুসৰি ১৪,০০০ ৰ পৰা ৬০,৫০০ টকা। SIৰ বেতনত মূল বেতনৰ লগত ভাতা থাকে।',
    ),
    perks: [
      GuideText('Uniform and medical facilities.', 'পোছাক আৰু চিকিৎসাৰ সুবিধা।'),
      GuideText('Housing in some postings.', 'কিছুমান পদায়নত আবাসৰ সুবিধা।'),
      GuideText('Promotion from the ranks.', 'পদোন্নতিৰ সুযোগ।'),
    ],
    approach: [
      GuideText('Start physical training now: running, endurance and jumping.', 'এতিয়াই শাৰীৰিক প্ৰশিক্ষণ আৰম্ভ কৰক: দৌৰ, সহনশীলতা আৰু লাফ।'),
      GuideText('For the written test, focus on general knowledge, Assam history, basic maths and reasoning.', 'লিখিত পৰীক্ষাৰ বাবে সাধাৰণ জ্ঞান, অসমৰ ইতিহাস, মূল গণিত আৰু যুক্তিত গুৰুত্ব দিয়ক।'),
      GuideText('Practise 100-question sets to build speed.', 'গতি বঢ়াবলৈ ১০০ প্ৰশ্নৰ সেট অনুশীলন কৰক।'),
    ],
    weekPlan: [
      GuideText('Weeks 1–4: daily running and strength training; read GK daily.', '১–৪ সপ্তাহ: প্ৰতিদিনে দৌৰ আৰু শক্তি প্ৰশিক্ষণ; প্ৰতিদিনে সাধাৰণ জ্ঞান পঢ়ক।'),
      GuideText('Weeks 5–8: Assam history, maths and reasoning.', '৫–৮ সপ্তাহ: অসমৰ ইতিহাস, গণিত আৰু যুক্তি।'),
      GuideText('Week 9 onward: 100-question mock tests twice a week.', '৯ সপ্তাহৰ পৰা: সপ্তাহে দুবাৰ ১০০ প্ৰশ্নৰ মক টেষ্ট।'),
    ],
  ),
];
