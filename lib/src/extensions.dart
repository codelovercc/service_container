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
