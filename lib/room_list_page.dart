import 'package:material_ui/material_ui.dart';

import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = Color.alphaBlend(scheme.primary.withAlpha(22), scheme.surface);

    return Scaffold(
      backgroundColor: tint,
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: Icon(
                    Icons.event_available,
                    size: 18,
                    color: scheme.primary,
                  ),
                  label: Text('Check-in ${widget.checkIn}'),
                  backgroundColor: scheme.surface,
                  side: BorderSide(color: scheme.secondary),
                ),
                Chip(
                  avatar: Icon(
                    Icons.people_alt,
                    size: 18,
                    color: scheme.primary,
                  ),
                  label: Text(
                    '${widget.guests} ${widget.guests == 1 ? 'guest' : 'guests'}',
                  ),
                  backgroundColor: scheme.surface,
                  side: BorderSide(color: scheme.secondary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Animation 2: fade-in + slide-up entrance for the room panels
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 32 * (1 - t)),
                  child: child,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ExpansionPanelList(
                  expansionCallback: (int index, bool isExpanded) {
                    setState(() {
                      _rooms[index].isExpanded = isExpanded;
                    });
                  },
                  children: _rooms.map<ExpansionPanel>((RoomType room) {
                    return ExpansionPanel(
                      isExpanded: room.isExpanded,
                      canTapOnHeader: true,
                      headerBuilder: (BuildContext context, bool isExpanded) {
                        return ListTile(
                          leading: Icon(room.icon, color: scheme.primary),
                          title: Text(room.name),
                        );
                      },
                      body: ListTile(title: Text(room.description)),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
