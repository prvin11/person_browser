import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:person_browser/features/home/domain/failures/failure.dart';
import 'package:person_browser/features/home/domain/repository/person_repository.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_event.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_state.dart';

class PersonDataBloc extends Bloc<PersonDataEvent, PersonDataState> {
  final PersonRepository personRepository;

  PersonDataBloc(this.personRepository) : super(PersonDataInitialState()) {
    on<FetchPersonDataEvent>((event, emit) async {
      emit(PersonDataLoadingState());

      try {
        final personsList = await personRepository.fetchPersonData();
        if(personsList.isEmpty){
          emit(PersonEmptyDataState());
        } else {
          emit(PersonDataLoadedState(personsList));
        }
      } on Failure catch (failure) {
        emit(PersonDataErrorState(failure.message));
      } catch (_) {
        emit(PersonDataErrorState('Failed to load persons. Please try again.'));
      }
    });

    on<SearchPersonDataEvent>((event, emit) {
      final query = event.query.trim();
      if (query.isEmpty) {
        return emit(PersonDataLoadedState(event.personList));
      }

      final filteredPersonList = event.personList.where((person) {
        return person.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
      emit(PersonDataLoadedState(filteredPersonList));
    });
  }
}
