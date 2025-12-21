// Import Bootstrap (if not already there)
import * as bootstrap from "bootstrap"

// This forces the dropdowns to work on every page load (Turbo fix)
document.addEventListener("turbo:load", () => {
  var dropdownElementList = [].slice.call(document.querySelectorAll('.dropdown-toggle'))
  var dropdownList = dropdownElementList.map(function (dropdownToggleEl) {
    return new bootstrap.Dropdown(dropdownToggleEl)
  })
})