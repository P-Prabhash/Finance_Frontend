enum NetworkStatus { online, offline }

class NetworkStatusService {
  static NetworkStatus _status = NetworkStatus.online;

  static NetworkStatus get currentStatus => _status;

  static void setStatus(NetworkStatus status) {
    _status = status;
  }
}
