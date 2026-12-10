const sampleQuizzes = <Map<String, Object>>[
  {
    'id': 'polity-basics-test',
    'data': <String, Object>{
      'title_en': 'Indian Polity: Basics Test',
      'title_as': 'ভাৰতীয় ৰাজনীতি: মূল কথাৰ পৰীক্ষা',
      'subject': 'polity',
      'exams': ['apsc', 'adre', 'assam_police', 'upsc', 'ssc'],
      'order': 1,
      'minutes': 5,
      'negativeMark': 0.25,
    },
    'questions': <Map<String, Object>>[
      {
        'question_en': 'When did the Constitution of India come into force?',
        'question_as': 'ভাৰতৰ সংবিধান কেতিয়া বলবৎ হৈছিল?',
        'options_en': ['26 November 1949', '26 January 1950', '15 August 1947', '9 December 1946'],
        'options_as': ['২৬ নৱেম্বৰ ১৯৪৯', '২৬ জানুৱাৰী ১৯৫০', '১৫ আগষ্ট ১৯৪৭', '৯ ডিচেম্বৰ ১৯৪৬'],
        'answer': 1,
        'explanation_en':
            'It was adopted on 26 November 1949 and came into force on 26 January 1950, which is celebrated as Republic Day.',
        'explanation_as':
            '১৯৪৯ চনৰ ২৬ নৱেম্বৰত সংবিধান গ্ৰহণ কৰা হৈছিল আৰু ১৯৫০ চনৰ ২৬ জানুৱাৰীত বলবৎ হৈছিল, যিটো গণৰাজ্য দিৱস হিচাপে পালন কৰা হয়।',
      },
      {
        'question_en': 'Who chaired the Drafting Committee of the Constitution?',
        'question_as': 'সংবিধানৰ খচৰা সমিতিৰ সভাপতি কোন আছিল?',
        'options_en': ['Dr Rajendra Prasad', 'Jawaharlal Nehru', 'Dr B. R. Ambedkar', 'Sardar Vallabhbhai Patel'],
        'options_as': ['ড° ৰাজেন্দ্ৰ প্ৰসাদ', 'জৱাহৰলাল নেহৰু', 'ড° বি. আৰ. আম্বেদকাৰ', 'সৰ্দাৰ বল্লভভাই পেটেল'],
        'answer': 2,
        'explanation_en':
            'Dr B. R. Ambedkar chaired the Drafting Committee. Dr Rajendra Prasad was the President of the Constituent Assembly.',
        'explanation_as':
            'ড° বি. আৰ. আম্বেদকাৰ খচৰা সমিতিৰ সভাপতি আছিল। ড° ৰাজেন্দ্ৰ প্ৰসাদ সংবিধান সভাৰ সভাপতি আছিল।',
      },
      {
        'question_en': 'Which Amendment added the words "Socialist" and "Secular" to the Preamble?',
        'question_as': 'কোনটো সংশোধনীয়ে প্ৰস্তাৱনাত "সমাজবাদী" আৰু "ধৰ্মনিৰপেক্ষ" শব্দ যোগ কৰিছিল?',
        'options_en': ['42nd Amendment (1976)', '44th Amendment (1978)', '1st Amendment (1951)', '73rd Amendment (1992)'],
        'options_as': ['৪২তম সংশোধনী (১৯৭৬)', '৪৪তম সংশোধনী (১৯৭৮)', '১ম সংশোধনী (১৯৫১)', '৭৩তম সংশোধনী (১৯৯২)'],
        'answer': 0,
        'explanation_en':
            'The 42nd Amendment Act, 1976 added the words "Socialist", "Secular" and "Integrity" to the Preamble.',
        'explanation_as':
            '১৯৭৬ চনৰ ৪২তম সংশোধনী আইনে প্ৰস্তাৱনাত "সমাজবাদী", "ধৰ্মনিৰপেক্ষ" আৰু "সংহতি" শব্দ যোগ কৰিছিল।',
      },
      {
        'question_en':
            'Which Article gives the right to move the Supreme Court directly to enforce Fundamental Rights?',
        'question_as':
            'মৌলিক অধিকাৰ বলবৎ কৰিবলৈ পোনপটীয়াকৈ উচ্চতম ন্যায়ালয়লৈ যোৱাৰ অধিকাৰ কোনটো অনুচ্ছেদে দিয়ে?',
        'options_en': ['Article 19', 'Article 21', 'Article 32', 'Article 226'],
        'options_as': ['অনুচ্ছেদ ১৯', 'অনুচ্ছেদ ২১', 'অনুচ্ছেদ ৩২', 'অনুচ্ছেদ ২২৬'],
        'answer': 2,
        'explanation_en':
            'Article 32 lets a person go directly to the Supreme Court. Article 226 gives a similar power to the High Courts.',
        'explanation_as':
            'অনুচ্ছেদ ৩২-এ পোনপটীয়াকৈ উচ্চতম ন্যায়ালয়লৈ যোৱাৰ অধিকাৰ দিয়ে। অনুচ্ছেদ ২২৬-এ উচ্চ ন্যায়ালয়সমূহক একে ধৰণৰ ক্ষমতা দিয়ে।',
      },
      {
        'question_en': 'What is the Right to Property today?',
        'question_as': 'বৰ্তমান সম্পত্তিৰ অধিকাৰ কি?',
        'options_en': [
          'A Fundamental Right',
          'A legal right under Article 300A',
          'A Directive Principle',
          'A Fundamental Duty',
        ],
        'options_as': [
          'এটা মৌলিক অধিকাৰ',
          'অনুচ্ছেদ ৩০০ক-ৰ অধীনত এটা আইনী অধিকাৰ',
          'ৰাজ্যৰ এটা নীতি-নিৰ্দেশক নীতি',
          'এটা মৌলিক কৰ্তব্য',
        ],
        'answer': 1,
        'explanation_en':
            'The 44th Amendment Act, 1978 removed it from the Fundamental Rights. It is now a legal right under Article 300A.',
        'explanation_as':
            '১৯৭৮ চনৰ ৪৪তম সংশোধনী আইনে ইয়াক মৌলিক অধিকাৰৰ তালিকাৰ পৰা আঁতৰাইছিল। এতিয়া ই অনুচ্ছেদ ৩০০ক-ৰ অধীনত এটা আইনী অধিকাৰ।',
      },
    ],
  },
  {
    'id': 'ahom-history-test',
    'data': <String, Object>{
      'title_en': 'History of Assam: Ahom Test',
      'title_as': 'অসমৰ ইতিহাস: আহোম পৰীক্ষা',
      'subject': 'assam_history',
      'exams': ['apsc', 'adre', 'assam_police'],
      'order': 2,
      'minutes': 5,
      'negativeMark': 0.25,
    },
    'questions': <Map<String, Object>>[
      {
        'question_en': 'Who founded the Ahom kingdom?',
        'question_as': 'আহোম ৰাজ্য কোনে প্ৰতিষ্ঠা কৰিছিল?',
        'options_en': ['Lachit Borphukan', 'Sukaphaa', 'Rudra Singha', 'Pratap Singha'],
        'options_as': ['লাচিত বৰফুকন', 'চুকাফা', 'ৰুদ্ৰ সিংহ', 'প্ৰতাপ সিংহ'],
        'answer': 1,
        'explanation_en': 'Sukaphaa, a Tai prince, founded the Ahom kingdom in 1228.',
        'explanation_as': 'তাই ৰাজকুমাৰ চুকাফাই ১২২৮ চনত আহোম ৰাজ্য প্ৰতিষ্ঠা কৰিছিল।',
      },
      {
        'question_en': 'In which year was the Ahom kingdom founded?',
        'question_as': 'আহোম ৰাজ্য কোন চনত প্ৰতিষ্ঠা হৈছিল?',
        'options_en': ['1228', '1671', '1826', '1528'],
        'options_as': ['১২২৮', '১৬৭১', '১৮২৬', '১৫২৮'],
        'answer': 0,
        'explanation_en':
            'Sukaphaa crossed the Patkai hills and founded the kingdom in 1228. 1671 is the Battle of Saraighat and 1826 is the Treaty of Yandabo.',
        'explanation_as':
            'চুকাফাই পাটকাই পাহাৰ অতিক্ৰম কৰি ১২২৮ চনত ৰাজ্যখন প্ৰতিষ্ঠা কৰিছিল। ১৬৭১ চন শৰাইঘাটৰ যুদ্ধ আৰু ১৮২৬ চন ইয়াণ্ডাবু সন্ধিৰ বছৰ।',
      },
      {
        'question_en': 'The Battle of Saraighat (1671) was fought between the Ahoms and:',
        'question_as': 'শৰাইঘাটৰ যুদ্ধ (১৬৭১) আহোম আৰু কাৰ মাজত হৈছিল?',
        'options_en': ['The Burmese', 'The Mughals', 'The British', 'The Koches'],
        'options_as': ['মান', 'মোগল', 'ব্ৰিটিছ', 'কোচ'],
        'answer': 1,
        'explanation_en':
            'The Ahoms, led by Lachit Borphukan, defeated the Mughal army led by Ram Singh.',
        'explanation_as':
            'লাচিত বৰফুকনৰ নেতৃত্বত আহোমসকলে ৰামসিংহৰ নেতৃত্বাধীন মোগল বাহিনীক পৰাস্ত কৰিছিল।',
      },
      {
        'question_en': 'On which day is Lachit Divas observed in Assam?',
        'question_as': 'অসমত লাচিত দিৱস কোন দিনা পালন কৰা হয়?',
        'options_en': ['2 December', '24 November', '26 January', '14 April'],
        'options_as': ['২ ডিচেম্বৰ', '২৪ নৱেম্বৰ', '২৬ জানুৱাৰী', '১৪ এপ্ৰিল'],
        'answer': 1,
        'explanation_en': '24 November is Lachit Divas. 2 December is Sukaphaa Divas (Asom Divas).',
        'explanation_as': '২৪ নৱেম্বৰ লাচিত দিৱস। ২ ডিচেম্বৰ চুকাফা দিৱস (অসম দিৱস)।',
      },
      {
        'question_en': 'Which treaty brought Assam under British control in 1826?',
        'question_as': '১৮২৬ চনত কোনখন সন্ধিৰ জৰিয়তে অসম ব্ৰিটিছৰ নিয়ন্ত্ৰণলৈ আহিছিল?',
        'options_en': ['Treaty of Yandabo', 'Treaty of Allahabad', 'Treaty of Salbai', 'Treaty of Gandamak'],
        'options_as': ['ইয়াণ্ডাবু সন্ধি', 'এলাহাবাদ সন্ধি', 'চালবাই সন্ধি', 'গণ্ডামাক সন্ধি'],
        'answer': 0,
        'explanation_en':
            'The Treaty of Yandabo, signed on 24 February 1826, ended the First Anglo-Burmese War and brought Assam under British control.',
        'explanation_as':
            '১৮২৬ চনৰ ২৪ ফেব্ৰুৱাৰীত স্বাক্ষৰিত ইয়াণ্ডাবু সন্ধিয়ে প্ৰথম ইংৰাজ-মান যুদ্ধৰ অন্ত পেলাইছিল আৰু অসম ব্ৰিটিছৰ নিয়ন্ত্ৰণলৈ আহিছিল।',
      },
    ],
  },
];
