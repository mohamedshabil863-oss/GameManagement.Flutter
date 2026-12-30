/// Backend endpoints, relative to `AppEnv.baseUrl` (…/api/v1).
abstract final class ApiUris {
  // Core
  static const login = '/core/login/';
  static const logout = '/core/logout/';
  static const createUser = '/core/user_creation/';
  static const users = '/core/list/users/';
  static String editUser(String id) => '/core/user/edit/$id/';
  static String adminTree(String adminId) => '/core/list/sub-dealer/$adminId/';

  // Games
  static const createBooking = '/game/create/booking/';
  static const addResult = '/game/add-result/';
  static const todaySales = '/game/today-sales/';
  static const setMonitor = '/game/set-monitor/';
  static const monitor = '/game/monitor/';
  static const winningReport = '/game/winning-report/';
  static const lotteryPrice = '/game/lottery/price-view/';
  static const addLotteryRate = '/game/lottery/add-rate/';
  static const blockNumber = '/game/block/booking-number/';
  static const blockedNumbers = '/game/blocked-numbers/';

  // The spec spells these two ways (booking-number-counts in the endpoint
  // sections, booking-numbercounts in its index); the client tries both.
  static const bookingCountPaths = ['/game/booking-number-counts/', '/game/booking-numbercounts/'];

  // Commission
  static const setCommission = '/commision/set/commission/';

  // Sales
  static String latestBooking(int gameId) => '/sales/latest-booking/$gameId/';
  static const salesReport = '/sales/sales-report/';
}
