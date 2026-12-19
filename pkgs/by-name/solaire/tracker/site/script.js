"use strict";

const divs = document.querySelectorAll(".url");

for (const div of divs) {
  const input = div.querySelector("input");
  const button = div.querySelector("button");

  input.addEventListener("focus", function () {
    this.select();
  });

  input.addEventListener("click", function () {
    this.select();
  });

  button.addEventListener("click", function () {
    input.focus();
    navigator.clipboard.writeText(input.value);
  });
}
