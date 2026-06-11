import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:person_browser/features/home/data/models/person.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_bloc.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_event.dart';
import 'package:person_browser/features/home/presentation/bloc/person_data/person_data_state.dart';
import 'package:person_browser/features/home/presentation/pages/person_details_page.dart';
import 'package:person_browser/features/home/presentation/pages/search_page.dart';
import 'package:person_browser/features/home/presentation/widgets/custom_search_bar.dart';

class PersonBrowserPage extends StatefulWidget {
  const PersonBrowserPage({super.key});

  @override
  State<PersonBrowserPage> createState() => _PersonBrowserPageState();
}

class _PersonBrowserPageState extends State<PersonBrowserPage> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget _buildInitialScreen(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Card(
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.people,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Discover people quickly',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Browse the latest person profiles with a single tap and search instantly across the list.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      context.read<PersonDataBloc>().add(
                        FetchPersonDataEvent(),
                      );
                    },
                    child: const Text('Load persons'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(Person currentPerson) {
    return ListTile(
      minVerticalPadding: 10,
      contentPadding: EdgeInsets.all(10),
      title: Text(currentPerson.name),
      subtitle: Text("${currentPerson.profession} · ${currentPerson.location}"),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CircleAvatar(child: Image.network(currentPerson.imageUrl)),
      ),
      onTap: () => _onPersonTapped(currentPerson),
    );
  }

  void _onPersonTapped(Person currentPerson) {
    final personBloc = context.read<PersonDataBloc>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: personBloc,
          child: PersonDetailsPage(person: currentPerson),
        ),
      ),
    );
  }

  Widget _buildCustomSearchBar(List<Person> personList) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: CustomSearchBar(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SearchPage(List.from(personList)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Text("Fetching person details..."),
          CircularProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildEmptyScreen() {
    return Center(child: Text("No people found in the data"));
  }

  Widget _buildLoadedScreen(List<Person> personList) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<PersonDataBloc>().add(FetchPersonDataEvent());
        await Future<void>.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: personList.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildCustomSearchBar(personList);
          }
          return _buildListTile(personList[index - 1]);
        },
      ),
    );
  }

  Widget _buildErrorScreen(String message, BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<PersonDataBloc>().add(FetchPersonDataEvent());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildWidgetAccordingToState(
    BuildContext context,
    PersonDataState state,
  ) {
    switch (state) {
      case PersonDataLoadingState():
        return _buildLoadingScreen();

      case PersonDataLoadedState():
        return _buildLoadedScreen(state.persons);

      case PersonEmptyDataState():
        return _buildEmptyScreen();

      case PersonDataErrorState():
        return _buildErrorScreen(state.errorDetail, context);

      default:
        return _buildInitialScreen(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Person Browser",
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: BlocConsumer<PersonDataBloc, PersonDataState>(
        listenWhen: (previous, current) => current is PersonDataErrorState,
        listener: (BuildContext context, PersonDataState state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text((state as PersonDataErrorState).errorDetail),
            ),
          );
        },
        builder: (BuildContext context, PersonDataState state) {
          return _buildWidgetAccordingToState(context, state);
        },
      ),
    );
  }
}
