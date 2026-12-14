/// How long bloc tests wait, in real time, for a bloc's (fake) HTTP
/// requests to finish.
///
/// The fake backends answer at once, but `flutter test` runs the test files
/// in parallel, and on a busy machine a few tens of milliseconds weren't
/// always enough: different bloc tests failed on different runs. Keep these
/// generous; they only slow down the bloc tests, not the app.
library;

/// Before `verify`, for every request started in `act` to finish
/// (`blocTest(wait: blocWait)`).
const blocWait = Duration(milliseconds: 400);

/// Inside `act`, between one event and the next one that needs the first
/// one's result (e.g. load the bookings, then cancel one).
const blocStep = Duration(milliseconds: 200);
