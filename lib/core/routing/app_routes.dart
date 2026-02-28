class AppRoutes {
  static const tasks = '/tasks';
  static const taskNew = '/tasks/new';
  static const taskEdit = '/tasks/:id/edit';

  static String editTask(String id) => '/tasks/$id/edit';
}
