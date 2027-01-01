enum StudentView {
  home('Home', 0),
  preDeployment('Home', 0),
  internship('Internship details', 1),
  attendance('Attendance', 2),
  reports('Weekly reports', 3),
  profile('Profile', 4),
  explore('Explore HTEs', 1),
  placement('Placement details', 1),
  application('My application', 1),
  requirements('Requirements', 1),
  upload('Upload document', 1, false),
  verify('Verify attendance', 2, false),
  history('Attendance history', 2),
  exception('Attendance exception', 2, false),
  writeReport('New weekly report', 3, false),
  reviewReport('Review report draft', 3, false),
  performance('Performance', 3),
  careers('Career suggestions', 3, false),
  notifications('Notifications', 0, false),
  messages('Mr. Reyes', 1, false),
  completion('Internship completion', 1),
  editProfile('Edit profile', 4, false);

  const StudentView(this.title, this.tab, [this.navigation = true]);
  final String title;
  final int tab;
  final bool navigation;
}

typedef OpenStudentView = void Function(StudentView view);
