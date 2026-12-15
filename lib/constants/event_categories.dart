
class EventCategories {
  static const List<String> categories = [
    'Technology',
    'Workshop',
    'Seminar',
    'Sports',
    'Competition',
    'Conference',
    'Career Fair',
  ];

  static const Map<String, List<String>> categoryTags = {
    'Technology': [
      'Flutter',
      'Mobile App Development',
      'Web Development',
      'React',
      'Artificial Intelligence',
      'Machine Learning',
      'Python',
      'Java',
      'Cyber Security',
      'Cloud Computing',
      'Data Science',
      'Blockchain',
    ],

    'Workshop': [
      'Programming',
      'Practical Training',
      'Web Development',
      'Mobile App Development',
      'Graphic Design',
      'Communication Skills',
      'Leadership',
      'Career Skills',
    ],

    'Seminar': [
      'Technology',
      'Education',
      'Entrepreneurship',
      'Career Guidance',
      'Islamic',
      'Motivation',
      'Research',
      'Personal Development',
    ],

    'Sports': [
      'Cricket',
      'Football',
      'Badminton',
      'Basketball',
      'Volleyball',
      'Esports',
      'Fitness',
      'Athletics',
    ],

    'Competition': [
      'Programming',
      'Hackathon',
      'Web Development',
      'App Development',
      'Gaming',
      'Quiz',
      'Debate',
      'Robotics',
    ],

    'Conference': [
      'Technology',
      'Artificial Intelligence',
      'Research',
      'Business',
      'Entrepreneurship',
      'Education',
      'Innovation',
      'Networking',
    ],

    'Career Fair': [
      'Jobs',
      'Internships',
      'Software Engineering',
      'IT',
      'Business',
      'Networking',
      'Resume Building',
      'Interview Preparation',
    ],
  };

  static List<String> getTagsForCategory(String category) {
    return categoryTags[category] ?? [];
  }
}
