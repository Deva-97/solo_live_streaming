import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/gradient_background.dart';
import '../../../live/presentation/screens/watch_live_screen.dart';
import '../providers/rooms_provider.dart';

class LiveRoomsScreen extends StatefulWidget {
  const LiveRoomsScreen({super.key});

  @override
  State<LiveRoomsScreen> createState() => _LiveRoomsScreenState();
}

class _LiveRoomsScreenState extends State<LiveRoomsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RoomsProvider>().startObservingLiveRooms();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Rooms')),
      body: GradientBackground(
        child: Consumer<RoomsProvider>(
          builder:
              (
                BuildContext context,
                RoomsProvider roomsProvider,
                Widget? child,
              ) {
                if (roomsProvider.isLoading &&
                    roomsProvider.liveRooms.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (roomsProvider.errorMessage != null &&
                    roomsProvider.liveRooms.isEmpty) {
                  return Center(child: Text(roomsProvider.errorMessage!));
                }

                if (roomsProvider.liveRooms.isEmpty) {
                  return const Center(child: Text('No live rooms right now.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: roomsProvider.liveRooms.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final room = roomsProvider.liveRooms[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.wifi_tethering),
                        ),
                        title: Text(room.hostName),
                        subtitle: Text('Room: ${room.livekitRoomName}'),
                        trailing: FilledButton.tonal(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => WatchLiveScreen(room: room),
                              ),
                            );
                          },
                          child: const Text('Watch'),
                        ),
                      ),
                    );
                  },
                );
              },
        ),
      ),
    );
  }
}
