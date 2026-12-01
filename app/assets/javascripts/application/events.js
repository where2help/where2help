// New shift rows (cocoon) start where the previous shift ended and last as
// long as it did; day and month/year are copied, with day rollover past
// midnight. Select order per shift: starts_at 3i 2i 1i 4i 5i, ends_at 3i 2i 1i 4i 5i.
$(document).on("cocoon:after-insert", function(event, insertedItem) {
  var selects = $(insertedItem).find("select");

  var inserted = $("div.inserted-fields");
  var lastEntry = inserted[inserted.length - 2];
  var lastSelects = $(lastEntry).find("select");

  [0, 1, 2, 4, 5, 6, 7, 9].forEach(function(i) {
    selects[i].value = lastSelects[i].value;
  });

  // set starts_at hour
  selects[3].value = lastSelects[8].value;

  // hour overflow handling
  var endhour = ((2 * parseInt(lastSelects[8].value) - parseInt(lastSelects[3].value)) % 24 + 24) % 24;

  // day overflow handling
  if (endhour < parseInt(lastSelects[8].value)) {
    selects[5].value = parseInt(selects[5].value) + 1;
  }

  // sets ends_at hour
  selects[8].value = ("0" + endhour).slice(-2);
});

document.addEventListener("turbolinks:load", function() {
  var updateCoordinates = function(suggestion) {
    var coords = suggestion.geometry.coordinates;
    $(".address-autocomplete-lng").val(coords[0]);
    $(".address-autocomplete-lat").val(coords[1]);

    var props = suggestion.properties;
    var approximateAddress =
      props && props["Bezirk"] && props["Municipality"]
        ? props["Bezirk"] + ". Bezirk, " + props["Municipality"]
        : "";
    $(".address-autocomplete-approximate-address").val(approximateAddress);
  };

  var districtToZip = function(district) {
    district = district.replace(/,.*/, "");
    if (district.length > 1) {
      return "1" + district + "0";
    } else {
      return "10" + district + "0";
    }
  };

  var formatAddress = function(properties) {
    var zip = properties.PostalCode;
    if (zip == null) zip = districtToZip(properties.Bezirk);
    return zip + ", " + properties.Adresse;
  };

  var addressSearch = new Bloodhound({
    datumTokenizer: Bloodhound.tokenizers.obj.whitespace("value"),
    queryTokenizer: Bloodhound.tokenizers.whitespace,
    limit: 7,
    remote: {
      url: "https://data.wien.gv.at/daten/OGDAddressService.svc/GetAddressInfo?Address=%QUERY&crs=EPSG:4326",
      filter: function(addresses) {
        updateCoordinates(addresses.features[0]);
        return addresses.features;
      },
      wildcard: "%QUERY"
    }
  });

  addressSearch.initialize();

  $(".address-autocomplete").typeahead(null, {
    name: "addresse",
    source: addressSearch,
    displayKey: function(data) {
      return formatAddress(data.properties);
    },
    templates: {
      suggestion: function(data) {
        return "<span>" + data.properties.Adresse + " <small class='district'>" + data.properties.Bezirk + ". Bezirk</small></span>";
      }
    }
  }).on("typeahead:selected typeahead:autocompleted", function(event, suggestion) {
    updateCoordinates(suggestion);
  });

  $(".filter-select").on("change", function() {
    var value = $(this).val();
    window.location.href = window.location.href.split("?")[0] + "?filter=" + value;
  });
});
