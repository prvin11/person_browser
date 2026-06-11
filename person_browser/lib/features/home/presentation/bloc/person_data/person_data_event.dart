import 'package:person_browser/features/home/data/models/person.dart';

abstract class PersonDataEvent {}

class FetchPersonDataEvent extends PersonDataEvent {}

class SearchPersonDataEvent extends PersonDataEvent {
  final List<Person> personList;
  final String query;
  SearchPersonDataEvent(this.query,this.personList);
}
