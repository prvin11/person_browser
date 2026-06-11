import 'package:person_browser/features/home/data/models/person.dart';

abstract class PersonDataState {}

class PersonDataInitialState extends PersonDataState {}

class PersonDataLoadingState extends PersonDataState {}

class PersonDataLoadedState extends PersonDataState {
  final List<Person> persons;

  PersonDataLoadedState(this.persons);
}

class PersonEmptyDataState extends PersonDataState {}

class PersonDataErrorState extends PersonDataState {
  final String errorDetail;

  PersonDataErrorState(this.errorDetail);
}