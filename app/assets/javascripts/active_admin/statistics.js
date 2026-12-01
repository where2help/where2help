// Admin dashboard "In definiertem Zeitraum" tab: posts the date range to
// admin/dashboard/date_filtered and fills the statistics fields from the
// JSON response ({ update_fields: { <name>: <value>, ... } }). Plain fetch,
// no jQuery or rails-ujs, so it keeps working once ActiveAdmin drops them.
document.addEventListener("DOMContentLoaded", function() {
  var form = document.getElementById("statistics-date-form");
  if (!form) return;

  var rows = function() {
    return Array.prototype.slice.call(document.querySelectorAll(".statistics-result-row"));
  };

  Array.prototype.forEach.call(form.querySelectorAll(".datepicker"), function(input) {
    input.addEventListener("change", function() {
      rows().forEach(function(row) { row.style.opacity = 0.5; });
    });
  });

  form.addEventListener("submit", function(event) {
    event.preventDefault();
    var token = document.querySelector('meta[name="csrf-token"]');

    fetch(form.action, {
      method: "POST",
      body: new FormData(form),
      headers: {
        "Accept": "application/json",
        "X-CSRF-Token": token ? token.content : ""
      },
      credentials: "same-origin"
    })
      .then(function(response) {
        if (!response.ok) throw new Error(response.status + " " + response.statusText);
        return response.json();
      })
      .then(function(data) {
        Object.keys(data.update_fields).forEach(function(name) {
          var field = document.getElementById("statistics-field-" + name);
          if (field) field.textContent = data.update_fields[name];
        });
        rows().forEach(function(row) {
          row.style.display = "";
          row.style.opacity = 1.0;
        });
      })
      .catch(function(error) {
        alert("Fehler beim Laden der Statistik: " + error.message);
      });
  });
});
