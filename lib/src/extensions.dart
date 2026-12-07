part of 'service_container_base.dart';

/// Extension methods for [IServiceProvider]
extension ServiceProviderExtensions on IServiceProvider {
  /// Get a service iterable by [descriptors]
  ///
  /// Returns an iterable of the service instances.
  Iterable<Object> getServices(Iterable<ServiceDescriptor> descriptors) {
    // Ensure that transient services in the collection of service instances returned by the iteration are not created multiple times in multiple iterations.
    return descriptors.map<Object>((d) => getService<dynamic>(d)).toList(growable: false);
  }

  /// Get a service iterable by [descriptors]
  ///
  /// - [T] The type of the service
  /// - [descriptors] The service descriptors
  ///
  /// Returns an iterable of the service instances of type [T].
  Iterable<T> getServicesOfType<T>(Iterable<ServiceDescriptor<T>> descriptors) {
    // Ensure that transient services in the collection of service instances returned by the iteration are not created multiple times in multiple iterations.
    return descriptors.map<T>((d) => getService(d)).toList(growable: false);
  }
}

/// Transient services disposable object. it holds the transient services that need to dispose after use.
class TransientServicesDisposable implements IDisposable, IAsyncDisposable {
  final List<Object> _services;

  TransientServicesDisposable._({required List<Object> services}) : _services = services;

  @override
  void dispose() {
    for (final s in _services) {
      if (s is IDisposable) {
        s.dispose();
      } else if (s is IAsyncDisposable) {
        s.disposeAsync();
      }
    }
    _services.clear();
  }

  @override
  Future<void> disposeAsync() async {
    for (final s in _services) {
      if (s is IDisposable) {
        s.dispose();
      } else if (s is IAsyncDisposable) {
        await s.disposeAsync();
      }
    }
    _services.clear();
  }
}

extension TransientDisposableExtensions on IServiceProvider {
  /// Get a service iterable by [descriptors]
  ///
  /// Returns a [TransientServicesDisposable] and an iterable of the service instances.
  (TransientServicesDisposable d, Iterable<Object>) getTransientsDisposable(Iterable<ServiceDescriptor> descriptors) {
    final List<Object> transients = [];
    try {
      final services = descriptors.map<Object>((d) {
        final s = getService(d);
        if (d is TransientDescriptor) {
          transients.add(s);
        }
        return s;
      }).toList(growable: false);
      return (TransientServicesDisposable._(services: transients), services);
    } catch (_) {
      TransientServicesDisposable._(services: transients).dispose();
      rethrow;
    }
  }

  /// Get a service iterable by [descriptors]
  ///
  /// - [T] The type of the service
  /// - [descriptors] The service descriptors
  ///
  /// Returns a [TransientServicesDisposable] and an iterable of the service instances of type [T].
  (TransientServicesDisposable d, Iterable<T>) getTransientsDisposableOfType<T>(
      Iterable<ServiceDescriptor<T>> descriptors) {
    final (d, services) = getTransientsDisposable(descriptors);
    return (d, services.cast<T>().toList(growable: false));
  }
}
