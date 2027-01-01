import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_page.dart';
import '../../../core/music/music_models.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/search_field.dart';
import '../../library/application/library_controller.dart';
import '../../library/application/track_search.dart';

class SelectSongsScreen extends ConsumerStatefulWidget {
  const SelectSongsScreen({super.key, required this.playlistId});
  final String playlistId;
  @override
  ConsumerState<SelectSongsScreen> createState() => _SelectSongsScreenState();
}

class _SelectSongsScreenState extends ConsumerState<SelectSongsScreen> {
  final _selected = <String>{};
  final _query = TextEditingController();
  final _search = TrackSearch();

  /// Checked songs among [_shown], counted once per result list.
  int _checkedShown = 0;
  List<Track> _shown = const [];

  @override
  void initState() {
    super.initState();
    _query.addListener(_changed);
    _search.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _query.dispose();
    _search.dispose();
    super.dispose();
  }

  void _toggle(Track track) {
    // The keyboard covers the docked confirmation.
    FocusScope.of(context).unfocus();
    setState(() {
      if (_selected.remove(track.id)) {
        _checkedShown--;
      } else {
        _selected.add(track.id);
        _checkedShown++;
      }
    });
  }

  void _toggleAll() {
    FocusScope.of(context).unfocus();
    final ids = _shown.map((track) => track.id);
    setState(() {
      if (_checkedShown == _shown.length) {
        _selected.removeAll(ids);
        _checkedShown = 0;
      } else {
        _selected.addAll(ids);
        _checkedShown = _shown.length;
      }
    });
  }

  void _confirm() {
    final added = ref
        .read(libraryProvider.notifier)
        .addTracks(widget.playlistId, _selected);
    if (added) {
      Navigator.pop(context);
    } else {
      notice(context, context.l10n.playlistLimit(maxPlaylistTracks));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final media = MediaQuery.of(context);
    final compact =
        media.size.height - media.padding.vertical < 500 ||
        media.textScaler.scale(14) > 21;
    _search.update(ref.watch(visibleTracksProvider), _query.text);
    final tracks = _search.results;
    if (!identical(tracks, _shown)) {
      _shown = tracks;
      _checkedShown = tracks
          .where((track) => _selected.contains(track.id))
          .length;
    }
    return SessionPage(
      title: l.selectSongs,
      // Leaves room for the list on short screens and with large text.
      showMiniPlayer: !compact,
      footer: DockedActions(
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const ValueKey('confirm-add-songs'),
            onPressed: _selected.isEmpty ? null : _confirm,
            child: Text(
              l.addSelected(_selected.length),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      child: ReadingList.builder(
        header: [
          SearchField(controller: _query, hint: l.searchHint),
          const SizedBox(height: 12),
          if (tracks.isEmpty)
            EmptyState(title: l.noResults)
          else
            CheckboxListTile(
              key: const ValueKey('select-all'),
              contentPadding: EdgeInsets.zero,
              tristate: true,
              value: _checkedShown == tracks.length
                  ? true
                  : _checkedShown == 0
                  ? false
                  : null,
              title: Text(l.selectAll),
              subtitle: Text(l.songCount(tracks.length)),
              onChanged: _search.isSearching ? null : (_) => _toggleAll(),
            ),
        ],
        itemCount: tracks.length,
        itemBuilder: (context, index) {
          final track = tracks[index];
          return CheckboxListTile(
            key: ValueKey('select-${track.id}'),
            contentPadding: EdgeInsets.zero,
            value: _selected.contains(track.id),
            title: Text(track.title),
            subtitle: Text(context.l10n.artistLabel(track.artist)),
            onChanged: (_) => _toggle(track),
          );
        },
      ),
    );
  }
}
