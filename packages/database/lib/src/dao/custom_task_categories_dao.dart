import 'package:database/database.dart';
import 'package:database/src/service/basic_dao.dart';

final class CustomTaskCategoriesDao extends BasicDao<CustomTaskCategories, CustomTaskCategory, SqlDatabase> {
  CustomTaskCategoriesDao(super.db, {required super.companionType});

  @override
  TableInfo<CustomTaskCategories, CustomTaskCategory> get table => db.customTaskCategories;

  /// Get all categories in the order of creation.
  Future<List<CustomTaskCategoryModel>> getAllCategories() async {
    final categories = await (select(table)..orderBy([(tbl) => OrderingTerm.asc(tbl.id)])).get();
    return categories.map(CustomTaskCategoryModel.fromTable).toList();
  }

  /// Get a category by [categoryId].
  Future<CustomTaskCategoryModel?> getCategoryById(CustomTaskCategoryId categoryId) async {
    final category = await getById(categoryId);
    return category == null ? null : CustomTaskCategoryModel.fromTable(category);
  }

  /// Insert a new category and return its id.
  Future<CustomTaskCategoryId> insertCategory(CustomTaskCategoryModel category) => insert(
    CustomTaskCategoriesCompanion.insert(
      title: category.title,
      endDate: Value(_storedDate(category.endDate)),
      isCompleted: Value(category.isCompleted),
      createdAt: category.createdAt,
      updatedAt: category.updatedAt,
    ),
  );

  /// Update the category with the id of [category].
  Future<void> updateCategory(CustomTaskCategoryModel category) => updateById(
    category.id,
    CustomTaskCategoriesCompanion(
      title: Value(category.title),
      endDate: Value(_storedDate(category.endDate)),
      isCompleted: Value(category.isCompleted),
      updatedAt: Value(category.updatedAt),
    ),
  );

  static DateTime? _storedDate(DateTime? date) => date == null ? null : DateTime.utc(date.year, date.month, date.day);
}
