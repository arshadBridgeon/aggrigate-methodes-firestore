import 'package:firebase_sum_task/feature/employee/data/model/model.dart';

import '../../../core/resut.dart';

class EmployeeStats {
  final int total;
  final double sumSalary;
  final double avgSalary;

  const EmployeeStats({
    required this.total,
    required this.sumSalary,
    required this.avgSalary,
  });
}

abstract class IEmployeeRepository {
  FutureResult<EmployeeModel> addEmployee(EmployeeModel employee);
  FutureResult<List<EmployeeModel>> getEmployees();
  FutureResult<EmployeeStats> getEmployeeStats();

  FutureResult<void> deleteEmployee(String id);
  FutureResult<void> updateEmployee({
    required String id,
    required String name,
    required double salary,
  });
}
