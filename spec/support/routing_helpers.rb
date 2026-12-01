module RoutingHelpers
  # Returns the HTTP status for a request, treating an unrouted path as 404
  # whether the test env re-raises routing errors or renders them.
  def status_for(method, path, **opts)
    public_send(method, path, **opts)
    response.status
  rescue ActionController::RoutingError
    404
  end
end
