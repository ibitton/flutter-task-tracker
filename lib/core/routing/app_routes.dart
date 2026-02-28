class AppRoutes {
  static const tasks = '/tasks';
  static const taskNew = '/tasks/new';
  static const taskDetail = '/tasks/:id';      // split-view: shows detail pane
  static const taskEdit = '/tasks/:id/edit';   // narrow: opens editor screen

  static String taskDetailPath(String id) => '/tasks/$id';
  static String editTask(String id) => '/tasks/$id/edit';
}
