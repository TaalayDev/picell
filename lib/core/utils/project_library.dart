import '../../data/models/project_model.dart';

/// Which projects the Studio grid shows.
enum ProjectFilter {
  all,
  cloud,
  local;

  bool matches(Project project) => switch (this) {
        ProjectFilter.all => true,
        ProjectFilter.cloud => project.isCloudSynced,
        ProjectFilter.local => !project.isCloudSynced,
      };
}

/// How the Studio grid is ordered.
enum ProjectSort { recent, name, size }

/// The projects matching [filter] and [query], in [sort] order.
List<Project> arrangeProjects(
  Iterable<Project> projects, {
  ProjectFilter filter = ProjectFilter.all,
  ProjectSort sort = ProjectSort.recent,
  String query = '',
}) {
  final needle = query.trim().toLowerCase();
  int recent(Project a, Project b) => b.editedAt.compareTo(a.editedAt);
  return [
    for (final project in projects)
      if (filter.matches(project) && project.name.toLowerCase().contains(needle)) project,
  ]..sort((a, b) {
      final order = switch (sort) {
        ProjectSort.recent => 0,
        ProjectSort.name => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        // Largest canvas first.
        ProjectSort.size => (b.width * b.height).compareTo(a.width * a.height),
      };
      return order != 0 ? order : recent(a, b);
    });
}

/// A new, independent local project with the content of [source]. It is not
/// tied to the original's cloud copy, and is not an example. The database
/// gives it its own ids and trial key on insert.
Project duplicateOf(Project source, {required String name, required DateTime now}) => source.copyWith(
      id: 0,
      name: name,
      createdAt: now,
      editedAt: now,
      isCloudSynced: false,
      clearRemoteId: true,
      isExample: false,
    );
