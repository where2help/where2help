document.addEventListener("turbolinks:load", function() {
  var initMap = function(mapContainer) {
    var lat = mapContainer.data("lat");
    var long = mapContainer.data("long");
    var map = L.map(mapContainer.attr("id"), { scrollWheelZoom: false });
    var osmUrl = "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png";
    var osmAttrib = 'Map data © <a href="http://openstreetmap.org">OpenStreetMap</a> contributors';
    var osm = new L.TileLayer(osmUrl, { minZoom: 8, maxZoom: 18, attribution: osmAttrib });
    map.setView(new L.LatLng(lat, long), 15);
    map.addLayer(osm);
    new L.marker([lat, long]).addTo(map);
    map.dragging.disable();
    map.getContainer().addEventListener("mouseover", function() {
      map.dragging.enable();
    });
    map.getContainer().addEventListener("mouseout", function() {
      map.dragging.disable();
    });
  };

  var mapContainer = $("[data-behavior='map-container']");
  if (mapContainer.length) initMap(mapContainer);
});
