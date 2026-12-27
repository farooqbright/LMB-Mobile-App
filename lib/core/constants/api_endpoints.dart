/// Path names only. Combine with [ApiConfig.uri].
class ApiEndpoints {
  ApiEndpoints._();

  static const String mobilePrefix = '/mobile';

  static const String login = '/mobile/auth/login';
  static const String changePassword = '/mobile/auth/password';
  static const String logout = '/mobile/auth/logout';
  static const String deleteAccount = '/mobile/auth/account';
  static const String device = '/mobile/auth/device';
  static const String me = '/mobile/auth/me';
  static const String mobileBroadcastAuth = '/mobile/broadcasting/auth';
  static const String teacherMyTimetable = '/mobile/teachers/my-timetable';
  static const String teacherAnnouncements = '/mobile/teachers/announcements';
  static const String teacherMyAttendance = '/mobile/teachers/my-attendance';
  static const String teacherMyAttendanceLocation =
      '/mobile/teachers/my-attendance/location';
  static const String teacherMyAttendanceMark = '/mobile/teachers/my-attendance/mark';
  static const String teacherMySalary = '/mobile/teachers/my-salary';
  static const String teacherMySalaryShow = '/mobile/teachers/my-salary/show';
  static const String teacherCurriculumSubjects =
      '/mobile/teachers/curriculum/subjects';
  static const String teacherCurriculumWeeks = '/mobile/teachers/curriculum/weeks';
  static const String teacherCurriculumWeekUpdate =
      '/mobile/teachers/curriculum/weeks/update';
  static const String teacherDailyDiaryClasses = '/mobile/teachers/daily-diary/classes';
  static const String teacherDailyDiarySubjects = '/mobile/teachers/daily-diary/subjects';
  static const String teacherDailyDiaryEntry = '/mobile/teachers/daily-diary/entry';
  static const String teacherDailyDiaryStore = '/mobile/teachers/daily-diary';
  static const String teacherDailyDiaryClass = '/mobile/teachers/daily-diary/class';
  static const String teacherDailyDiaryClassStore =
      '/mobile/teachers/daily-diary/class';
  static const String teacherSpecialTasks = '/mobile/teachers/special-tasks';
  static const String teacherSpecialTaskUnread =
      '/mobile/teachers/special-tasks/unread';
  static const String teacherSpecialTaskShow = '/mobile/teachers/special-tasks/show';
  static const String teacherSpecialTaskAssignees =
      '/mobile/teachers/special-tasks/assignees';
  static const String teacherSpecialTaskStatus =
      '/mobile/teachers/special-tasks/status';
  static const String teacherSpecialTaskComment =
      '/mobile/teachers/special-tasks/comments';
  static const String teacherMeetings = '/mobile/teachers/meetings';
  static const String teacherSpecialRemarks =
      '/mobile/teachers/daily-diary/special-remarks';
  static const String teacherSpecialRemarksStore =
      '/mobile/teachers/daily-diary/special-remarks';
  static const String teacherStudentProfile = '/mobile/teachers/students/profile';
  static const String teacherClassAttendanceClasses = '/mobile/teachers/class-attendance/classes';
  static const String teacherClassAttendanceMark = '/mobile/teachers/class-attendance/mark';
  static const String teacherClassAttendanceStore = '/mobile/teachers/class-attendance';
  static const String teacherExams = '/mobile/teachers/exams';
  static const String teacherExamShow = '/mobile/teachers/exams/show';
  static const String teacherExamMarks = '/mobile/teachers/exams/marks';
  static const String teacherExamMarksStore = '/mobile/teachers/exams/marks';
  static const String teacherPhaseTests = '/mobile/teachers/phase-tests';
  static const String teacherPhaseTestShow = '/mobile/teachers/phase-tests/show';
  static const String teacherPhaseTestMarks = '/mobile/teachers/phase-tests/marks';
  static const String teacherPhaseTestMarksStore =
      '/mobile/teachers/phase-tests/marks';
  static const String teacherAssessmentClasses = '/mobile/teachers/assessments/classes';
  static const String teacherAssessmentSubjects = '/mobile/teachers/assessments/subjects';
  static const String teacherAssessmentStore = '/mobile/teachers/assessments';
  static const String teacherAssessmentUpdate = '/mobile/teachers/assessments/update';
  static const String teacherAssessmentDelete = '/mobile/teachers/assessments/delete';
  static const String teacherAssessmentMarks = '/mobile/teachers/assessments/marks';
  static const String teacherAssessmentMarksStore = '/mobile/teachers/assessments/marks';
  static const String parentStudentProfile = '/mobile/parents/students/profile';
  static const String parentStudentAttendance = '/mobile/parents/students/attendance';
  static const String parentAnnouncements = '/mobile/parents/announcements';
  static const String parentStudentDailyDiary = '/mobile/parents/students/daily-diary';
  static const String parentStudentSpecialRemarks =
      '/mobile/parents/students/special-remarks';
  static const String parentStudentFeeVouchers = '/mobile/parents/students/fee-vouchers';
  static const String parentStudentTimetable = '/mobile/parents/students/timetable';
  static const String parentStudentCurriculum =
      '/mobile/parents/students/curriculum';
  static const String parentStudentCurriculumShow =
      '/mobile/parents/students/curriculum/show';
  static const String parentStudentCurriculumPdf =
      '/mobile/parents/students/curriculum/pdf';
  static const String parentStudentDailyDiaryPdf =
      '/mobile/parents/students/daily-diary/pdf';
  static const String parentStudentDatesheet =
      '/mobile/parents/students/datesheet';
  static const String parentStudentDatesheetPdf =
      '/mobile/parents/students/datesheet/pdf';
  static const String parentStudentResults = '/mobile/parents/students/results';
  static const String parentStudentResultsShow =
      '/mobile/parents/students/results/show';
  static const String parentStudentResultsPdf =
      '/mobile/parents/students/results/pdf';
}
