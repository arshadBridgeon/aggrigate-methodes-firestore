import 'package:firebase_sum_task/feature/repo/i_employee_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../employee/data/model/model.dart';

class EmployeeProvider extends ChangeNotifier {
  final IEmployeeRepository repo;
  EmployeeProvider(this.repo);

  bool isLoading = false;
  String? error;

  List<EmployeeModel> employees = [];
  EmployeeStats stats = const EmployeeStats(total: 0, sumSalary: 0, avgSalary: 0);

  Future<void> loadAll() async {
    isLoading = true;
    error = null;
    notifyListeners();

    final empRes = await repo.getEmployees();
    final statRes = await repo.getEmployeeStats();

    empRes.fold(
      (l) => error = l.errMsg,
      (r) => employees = r,
    );

    statRes.fold(
      (l) => error = l.errMsg,
      (r) => stats = r,
    );

    isLoading = false;
    notifyListeners();
  }

  Future<void> addEmployee(String name, double salary) async {
    final temp = EmployeeModel(
      id: '',
      name: name,
      salary: salary,
      createdAt: Timestamp.now(),
    );

    final res = await repo.addEmployee(temp);

    await res.fold(
      (l) async => error = l.errMsg,
      (r) async => await loadAll(),
    );

    notifyListeners();
  }

  Future<void> deleteEmployee(String id) async {
    final res = await repo.deleteEmployee(id);
    await res.fold(
      (l) async => error = l.errMsg,
      (r) async => await loadAll(),
    );
    notifyListeners();
  }

  Future<void> updateEmployee({
    required String id,
    required String name,
    required double salary,
  }) async {
    final res = await repo.updateEmployee(id: id, name: name, salary: salary);
    await res.fold(
      (l) async => error = l.errMsg,
      (r) async => await loadAll(),
    );
    notifyListeners();
  }
}
