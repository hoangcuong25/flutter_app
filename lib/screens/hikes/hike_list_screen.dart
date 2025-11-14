import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../db/db_helper.dart';
import '../../models/hike.dart';
import '../../providers/auth_provider.dart';
import 'hike_form_screen.dart';

class HikeListScreen extends StatefulWidget {
  @override _HikeListScreenState createState() => _HikeListScreenState();
}

class _HikeListScreenState extends State<HikeListScreen> {
  final _db = DBHelper();
  List<Hike> _hikes = [];
  bool _loading = true;
  String _searchQuery = '';
  List<Hike> _filtered = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _hikes = await _db.getAllHikes();
    _applySearch();
    setState(() => _loading = false);
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filtered = List.from(_hikes);
    } else {
      final q = _searchQuery.toLowerCase();
      _filtered = _hikes.where((h) {
        return h.name.toLowerCase().contains(q) ||
            h.location.toLowerCase().contains(q) ||
            h.date.toLowerCase().contains(q) ||
            h.difficulty.toLowerCase().contains(q);
      }).toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Hikes'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _load),
          IconButton(icon: Icon(Icons.delete_forever), onPressed: () async {
            final ok = await showDialog<bool>(context: context, builder: (ctx)=> AlertDialog(
              title: Text('Delete all?'),
              content: Text('Are you sure you want to delete all hikes?'),
              actions: [
                TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: Text('No')),
                ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: Text('Yes'))
              ],
            ));
            if (ok==true) {
              await _db.deleteAllHikes();
              await _load();
            }
          }),
          IconButton(icon: Icon(Icons.logout), onPressed: () {
            auth.logout();
            Navigator.pushReplacementNamed(context, '/login');
          })
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/hike_form').then((_) => _load()),
        child: Icon(Icons.add),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search hikes...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (v) {
                _searchQuery = v.trim();
                _applySearch();
              },
            ),
          ),

          // LIST
          Expanded(
            child: _filtered.isEmpty
                ? Center(child: Text('No hikes found'))
                : ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (ctx, i) {
                final h = _filtered[i];
                return ListTile(
                  title: Text(h.name),
                  subtitle: Text('${h.location} • ${h.date}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'edit') {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    HikeFormScreen(existing: h)));
                        await _load();
                      } else if (v == 'delete') {
                        final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Delete'),
                              content: Text('Delete this hike?'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: Text('No')),
                                ElevatedButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, true),
                                    child: Text('Yes'))
                              ],
                            ));
                        if (ok == true) {
                          await _db.deleteHike(h.id!);
                          await _load();
                        }
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                          value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                          value: 'delete', child: Text('Delete')),
                    ],
                  ),
                  onTap: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(h.name),
                        content: SingleChildScrollView(
                            child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text('Location: ${h.location}'),
                                  Text('Date: ${h.date}'),
                                  Text('Parking: ${h.parking ? 'Yes' : 'No'}'),
                                  Text('Length: ${h.length}'),
                                  Text('Difficulty: ${h.difficulty}'),
                                  if (h.description != null)
                                    Text('Description: ${h.description}'),
                                  if (h.extra1 != null)
                                    Text('Extra1: ${h.extra1}'),
                                  if (h.extra2 != null)
                                    Text('Extra2: ${h.extra2}'),
                                ])),
                        actions: [
                          TextButton(
                              onPressed: () =>
                                  Navigator.pop(context),
                              child: Text('Close'))
                        ],
                      )),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
