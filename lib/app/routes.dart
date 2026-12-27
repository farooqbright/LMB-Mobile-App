import 'package:flutter/material.dart';

import '../models/auth_session.dart';
import '../parent/screens/parent_attendance_view.dart';
import '../parent/screens/parent_daily_diary_view.dart';
import '../parent/screens/parent_dashboard_view.dart';
import '../parent/screens/parent_fee_vouchers_view.dart';
import '../parent/screens/parent_special_remarks_view.dart';
import '../parent/screens/parent_student_select_view.dart';
import '../parent/screens/parent_curriculum_view.dart';
import '../parent/screens/parent_datesheet_view.dart';
import '../parent/screens/parent_results_view.dart';
import '../parent/screens/parent_timetable_view.dart';
import '../services/session_store.dart';
import '../services/teacher_phase_test_service.dart';
import '../views/attendance/teacher_attendance_view.dart';
import '../views/auth/change_password_view.dart';
import '../views/auth/login_view.dart';
import '../views/branches/teacher_branch_select_view.dart';
import '../views/class_attendance/teacher_class_attendance_view.dart';
import '../views/curriculum/teacher_my_weeks_view.dart';
import '../views/dashboards/teacher_dashboard_view.dart';
import '../views/diary/teacher_daily_diary_view.dart';
import '../views/exams/teacher_exam_module_copy.dart';
import '../views/exams/teacher_exams_view.dart';
import '../views/profile/teacher_profile_view.dart';
import '../views/salary/teacher_salary_view.dart';
import '../views/meetings/teacher_meetings_view.dart';
import '../views/special_tasks/teacher_special_tasks_view.dart';
import '../views/splash/splash_view.dart';
import '../views/timetable/teacher_timetable_view.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String teacherDashboard = '/teacher-dashboard';
  static const String parentDashboard = '/parent-dashboard';
  static const String parentStudentSelect = '/parent-students';
  static const String parentAttendance = '/parent-attendance';
  static const String parentDailyDiary = '/parent-daily-diary';
  static const String parentSpecialRemarks = '/parent-special-remarks';
  static const String parentFeeVouchers = '/parent-fee-vouchers';
  static const String parentTimetable = '/parent-timetable';
  static const String parentCurriculum = '/parent-curriculum';
  static const String parentResults = '/parent-results';
  static const String parentDatesheet = '/parent-datesheet';
  static const String teacherProfile = '/teacher-profile';
  static const String teacherTimetable = '/teacher-timetable';
  static const String teacherAttendance = '/teacher-attendance';
  static const String teacherSalary = '/teacher-salary';
  static const String teacherDailyDiary = '/teacher-daily-diary';
  static const String teacherMyWeeks = '/teacher-my-weeks';
  static const String teacherSpecialRemarks = '/teacher-special-remarks';
  static const String teacherSpecialTasks = '/teacher-special-tasks';
  static const String teacherMeetings = '/teacher-meetings';
  static const String teacherClassAttendance = '/teacher-class-attendance';
  static const String teacherExams = '/teacher-exams';
  static const String teacherTestsHw = '/teacher-tests-hw';
  static const String teacherBranchSelect = '/teacher-branches';
  static const String changePassword = '/change-password';
  static const String deleteAccount = '/delete-account';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashView(),
        login: (_) => const LoginView(),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == teacherBranchSelect) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherBranchSelectView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherDashboard) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherDashboardView(session: session),
        settings: settings,
      );
    }

    if (settings.name == parentDashboard) {
      return _parentRoute(
        settings,
        (session) => ParentDashboardView(session: session),
      );
    }

    if (settings.name == parentStudentSelect) {
      return _parentRoute(
        settings,
        (session) => ParentStudentSelectView(session: session),
      );
    }

    if (settings.name == parentAttendance) {
      return _parentRoute(
        settings,
        (session) => ParentAttendanceView(session: session),
      );
    }

    if (settings.name == parentDailyDiary) {
      return _parentRoute(
        settings,
        (session) => ParentDailyDiaryView(session: session),
      );
    }

    if (settings.name == parentSpecialRemarks) {
      return _parentRoute(
        settings,
        (session) => ParentSpecialRemarksView(session: session),
      );
    }

    if (settings.name == parentFeeVouchers) {
      return _parentRoute(
        settings,
        (session) {
          if (!session.showParentFeeVouchers) {
            return ParentDashboardView(session: session);
          }
          return ParentFeeVouchersView(session: session);
        },
      );
    }

    if (settings.name == parentTimetable) {
      return _parentRoute(
        settings,
        (session) => ParentTimetableView(session: session),
      );
    }

    if (settings.name == parentCurriculum) {
      return _parentRoute(
        settings,
        (session) => ParentCurriculumView(session: session),
      );
    }

    if (settings.name == parentResults) {
      return _parentRoute(
        settings,
        (session) => ParentResultsView(session: session),
      );
    }

    if (settings.name == parentDatesheet) {
      return _parentRoute(
        settings,
        (session) => ParentDatesheetView(session: session),
      );
    }

    if (settings.name == teacherProfile) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherProfileView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherAttendance) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherAttendanceView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherSalary) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      if (!session.showTeacherMonthlySalary) {
        return MaterialPageRoute(
          builder: (_) => TeacherDashboardView(session: session),
          settings: settings,
        );
      }
      return MaterialPageRoute(
        builder: (_) => TeacherSalaryView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherTimetable) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherTimetableView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherDailyDiary) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherDailyDiaryView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherMyWeeks) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherMyWeeksView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherMeetings) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherMeetingsView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherSpecialTasks) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherSpecialTasksView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherSpecialRemarks) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherDailyDiaryView(
          session: session,
          forSpecialRemarks: true,
        ),
        settings: settings,
      );
    }

    if (settings.name == teacherClassAttendance) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherClassAttendanceView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherExams) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherExamsView(session: session),
        settings: settings,
      );
    }

    if (settings.name == teacherTestsHw) {
      final session = _sessionOf(settings);
      if (session == null || !session.isTeacher) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => TeacherExamsView(
          session: session,
          service: TeacherPhaseTestService(),
          copy: TeacherExamModuleCopy.phaseTests,
        ),
        settings: settings,
      );
    }

    if (settings.name == changePassword) {
      final session = _sessionOf(settings);
      if (session == null) {
        return MaterialPageRoute(builder: (_) => const LoginView());
      }
      return MaterialPageRoute(
        builder: (_) => ChangePasswordView(session: session),
        settings: settings,
      );
    }

    return null;
  }

  static String dashboardFor(AuthSession session) {
    if (session.isParent) {
      if (session.needsStudentSelection) return parentStudentSelect;
      return parentDashboard;
    }
    if (session.needsBranchSelection) return teacherBranchSelect;
    return teacherDashboard;
  }

  static Route<dynamic> _parentRoute(
    RouteSettings settings,
    Widget Function(AuthSession session) builder,
  ) {
    final session = _sessionOf(settings);
    if (session == null || !session.isParent) {
      return MaterialPageRoute(builder: (_) => const LoginView());
    }
    return MaterialPageRoute(
      builder: (_) => builder(session),
      settings: settings,
    );
  }

  static AuthSession? _sessionOf(RouteSettings settings) {
    final arguments = settings.arguments;
    if (arguments is AuthSession) return arguments;
    return SessionStore.instance.current;
  }
}
