$(function() {
  var dateForm = $("#statistics-date-form");
  if (dateForm.length === 0) return;

  dateForm.find(".datepicker").on("change", function() {
    $(".statistics-result-row").css("opacity", 0.5);
  });

  dateForm
    .on("ajax:success", function(e, data, status, xhr) {
      $.each(data.update_fields, function(name, value) {
        $("#statistics-field-" + name).text(value);
        $(".statistics-result-row").show().css("opacity", 1.0);
      });
    })
    .on("ajax:error", function(e, xhr, status, error) {
      alert("Fehler beim Laden der Statistik: " + error);
    });
});
