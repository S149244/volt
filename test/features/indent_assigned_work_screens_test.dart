import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/bloc/indent_assigned_work_bloc.dart';
import 'package:volt/features/acceptIndents_assignedWork/presentation/screens/indent_assigned_work_screens.dart';
import 'package:volt/features/acceptIndents_assignedWork/repository/indent_assigned_work_repo.dart';

void main() {
  testWidgets('assigned-work details omit Tender and indent references', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) =>
            IndentAssignedWorkBloc(repository: IndentAssignedWorkRepo()),
        child: const MaterialApp(
          home: IndentAssignedWorkScreens(showDetails: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tender / indent'), findsNothing);
    expect(find.text('TND-20031'), findsNothing);
    expect(find.text('IND-30042'), findsNothing);
    expect(find.text('SHP-100245'), findsOneWidget);
    expect(find.text('Final award / assignment'), findsOneWidget);
  });
}
