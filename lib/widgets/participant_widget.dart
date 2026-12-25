import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';

class ParticipantWidget extends StatefulWidget {
  final Participant participant;
  final void Function(Track)? onTrackSubscribed;

  const ParticipantWidget({
    required this.participant,
    this.onTrackSubscribed,
    super.key,
  });

  @override
  State<ParticipantWidget> createState() => _ParticipantWidgetState();
}
class _ParticipantWidgetState extends State<ParticipantWidget> {
  late final EventsListener<ParticipantEvent> _listener;

  @override
  void initState() {
    super.initState();
    _listener = widget.participant.createListener();

    _listener.on<TrackSubscribedEvent>((event) {
      if (widget.onTrackSubscribed != null) {
        widget.onTrackSubscribed!(event.track);
      }
    });
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Render participant info, mute status, etc.
    return Container(
      child: Text(widget.participant.identity),
    );
  }
}
