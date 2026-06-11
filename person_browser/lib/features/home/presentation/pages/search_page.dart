import 'package:flutter/material.dart';
import 'package:person_browser/features/home/data/models/person.dart';
import 'package:person_browser/features/home/presentation/pages/person_details_page.dart';

class SearchPage extends StatefulWidget {
  final List<Person> personList;
  const SearchPage(this.personList, {super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late List<Person> _filteredPersonList;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _filteredPersonList = List.from(widget.personList);
    _focusNode = FocusNode();
    _focusNode.hasFocus;
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget _buildListTile(Person currentPerson) {
    return ListTile(
      minVerticalPadding: 10,
      contentPadding: const EdgeInsets.all(10),
      title: Text(currentPerson.name),
      subtitle: Text("${currentPerson.profession} · ${currentPerson.location}"),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CircleAvatar(child: Image.network(currentPerson.imageUrl)),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PersonDetailsPage(person: currentPerson),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return SearchBar(
      focusNode: _focusNode,
      leading: BackButton(
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      elevation: WidgetStateProperty.all(0),
      onChanged: _onQueryChanged,
    );
  }

  void _onQueryChanged(String query) {
    setState(() {
      _filteredPersonList = widget.personList.where((person) {
        return person.name.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          // Added +1 for search bar behavior.
          itemCount: _filteredPersonList.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildSearchBar();
            }
            return _buildListTile(_filteredPersonList[index - 1]);
          },
        ),
      ),
    );
  }
}
