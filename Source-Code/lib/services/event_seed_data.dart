import '../models/team_event.dart';

abstract final class EventSeedData {
  static List<TeamEvent> buildInitialEvents() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      TeamEvent(
        id: 'ev_oakridge_practice',
        teamId: 'tm_oakridge_kickers',
        teamName: 'Oakridge Weekend Kickers',
        title: 'Saturday Morning 7-a-Side Practice',
        type: EventType.practice,
        date: today.add(const Duration(days: 2)),
        timeRange: '08:00 AM – 09:30 AM',
        venue: 'Oakridge Community Pitch',
        neighbourhood: 'Oakridge',
        organizerName: 'David Okafor',
        notes: 'Bring shin guards and a water bottle. Warm-up starts promptly.',
      ),
      TeamEvent(
        id: 'ev_civic_badminton',
        teamId: 'tm_civic_shuttles',
        teamName: 'Civic Hall Shuttle Club',
        title: 'Mixed Doubles Friendly Matches',
        type: EventType.game,
        date: today.add(const Duration(days: 3)),
        timeRange: '10:00 AM – 11:30 AM',
        venue: 'Civic Sports Hall, Court 2',
        neighbourhood: 'Central District',
        organizerName: 'Priya Nair',
        notes: 'Spare rackets available for beginners.',
      ),
      TeamEvent(
        id: 'ev_maple_5k',
        teamId: 'tm_maple_runners',
        teamName: 'Maple Bend Social Runners',
        title: 'Twilight Social 5K Run & Walk',
        type: EventType.event,
        date: today.add(const Duration(days: 5)),
        timeRange: '06:30 PM – 07:30 PM',
        venue: 'Maple Bend Trailhead',
        neighbourhood: 'Maple Bend',
        organizerName: 'Hannah Brooks',
        notes: 'Pace groups for walkers, joggers, and steady runners.',
      ),
      TeamEvent(
        id: 'ev_harbour_game',
        teamId: 'tm_harbour_hoops',
        teamName: 'Harbour Court Hoops',
        title: 'Neighbourhood Pickup Scrimmage',
        type: EventType.game,
        date: today.add(const Duration(days: 6)),
        timeRange: '07:00 PM – 08:30 PM',
        venue: 'Harbourfront Park Courts',
        neighbourhood: 'Harbourfront',
        organizerName: 'Marcus Chen',
        notes: 'Wear both a light and dark shirt if possible.',
      ),
      TeamEvent(
        id: 'ev_greenfield_social',
        teamId: 'tm_greenfield_xi',
        teamName: 'Greenfield Sunday XI',
        title: 'Sunday Morning Friendly & Tea',
        type: EventType.event,
        date: today.add(const Duration(days: 10)),
        timeRange: '07:30 AM – 10:30 AM',
        venue: 'Greenfield Cricket Oval',
        neighbourhood: 'Greenfield',
        organizerName: 'Arjun Menon',
        notes: 'Families and spectators welcome on the lawn.',
      ),
    ];
  }

  static Map<String, Map<String, AttendanceStatus>> buildInitialAttendance() {
    return {
      'ev_oakridge_practice': {
        'seed_u1': AttendanceStatus.going,
        'seed_u2': AttendanceStatus.going,
        'seed_u3': AttendanceStatus.maybe,
        'seed_u4': AttendanceStatus.cantAttend,
      },
      'ev_civic_badminton': {
        'seed_u5': AttendanceStatus.going,
        'seed_u6': AttendanceStatus.going,
        'seed_u7': AttendanceStatus.going,
      },
      'ev_maple_5k': {
        'seed_u8': AttendanceStatus.going,
        'seed_u9': AttendanceStatus.maybe,
        'seed_u10': AttendanceStatus.maybe,
      },
    };
  }
}
