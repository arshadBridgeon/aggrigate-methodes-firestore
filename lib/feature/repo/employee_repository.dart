import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_sum_task/feature/employee/data/model/model.dart';
import '../../../core/failure.dart';
import '../../../core/resut.dart';
import 'i_employee_repository.dart';

class EmployeeRepository implements IEmployeeRepository {
  final FirebaseFirestore _db;
  EmployeeRepository(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('employees');

  @override
  FutureResult<EmployeeModel> addEmployee(EmployeeModel employee) async {
    try {
      final doc = _col.doc();
      final now = Timestamp.now();

      await doc.set({
        'id': doc.id,
        'name': employee.name,
        'salary': employee.salary,
        'createdAt': now,
      });

      return right(employee.copyWith(id: doc.id, createdAt: now));
    } catch (e) {
      return left(MainFailure.generalFailure(errMsg: e.toString()));
    }
  }

  @override
  FutureResult<List<EmployeeModel>> getEmployees() async {
    try {
      final snap = await _col.orderBy('createdAt', descending: true).get();
      final list =
          snap.docs.map((d) => EmployeeModel.fromJson(d.data())).toList();
      return right(list);
    } catch (e) {
      return left(MainFailure.generalFailure(errMsg: e.toString()));
    }
  }

  @override
  FutureResult<EmployeeStats> getEmployeeStats() async {
    try {

      // count
      final countRes = await _col.count().get();

      final aggRes = await _col.aggregate(
        sum('salary'),
        average('salary'),
      ).get();

      return right(EmployeeStats(
        total: countRes.count ?? 0,

        // sum salary getting method
        sumSalary: ((aggRes.getSum('salary') ?? 0) as num).toDouble(),

        // average getting method
        avgSalary: ((aggRes.getAverage('salary') ?? 0) as num).toDouble(),
      ));
    } catch (e) {
      return left(MainFailure.generalFailure(errMsg: e.toString()));
    }
  }

  @override
  FutureResult<void> deleteEmployee(String id) async {
    try {
      await _col.doc(id).delete();
      return right(null);
    } catch (e) {
      return left(MainFailure.generalFailure(errMsg: e.toString()));
    }
  }

  @override
  FutureResult<void> updateEmployee({
    required String id,
    required String name,
    required double salary,
  }) async {
    try {
      await _col.doc(id).update({
        'name': name,
        'salary': salary,
      });
      return right(null);
    } catch (e) {
      return left(MainFailure.generalFailure(errMsg: e.toString()));
    }
  }
}
