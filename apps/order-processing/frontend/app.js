// Connect the browser forms to the Python API using same-origin HTTP requests.
// A same-origin request uses the protocol, host and port that served this page.
"use strict";

// Read the existing HTML elements once. Their IDs link this script to index.html.
const createForm = document.querySelector("#order-form");
const lookupForm = document.querySelector("#lookup-form");
const itemInput = document.querySelector("#item");
const quantityInput = document.querySelector("#quantity");
const orderIdInput = document.querySelector("#order-id");
const createButton = document.querySelector("#create-button");
const lookupButton = document.querySelector("#lookup-button");
const message = document.querySelector("#message");
const result = document.querySelector("#result");

// Display plain text. An item name must never become executable HTML.
function showOrder(order) {
  document.querySelector("#result-id").textContent = order.order_id;
  document.querySelector("#result-item").textContent = order.item;
  document.querySelector("#result-quantity").textContent = order.quantity;
  document.querySelector("#result-status").textContent = order.status;
  document.querySelector("#result-created").textContent = order.created_at;
  // Reveal the result only after a successful API response.
  result.hidden = false;
}

// Both forms share one request function and one error presentation method.
async function request(path, options = {}) {
  // Abort an unresponsive request after five seconds so the UI can recover.
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 5000);
  try {
    const response = await fetch(path, { ...options, signal: controller.signal });
    // The API returns JSON for successful requests and application errors.
    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.error || `Request failed with HTTP ${response.status}.`);
    }
    return data;
  } catch (error) {
    // Separate an API error message from connection and timeout failures.
    if (error.name === "AbortError") {
      throw new Error("The request timed out. Check that the Python API is running.");
    }
    if (error instanceof TypeError) {
      throw new Error("Cannot reach the Python API. Check the server and try again.");
    }
    throw error;
  } finally {
    // Clear the timeout after every success or failure.
    clearTimeout(timer);
  }
}

// Serialize UI requests. Prevent duplicate clicks and competing result updates.
function setBusy(busy) {
  createButton.disabled = busy;
  lookupButton.disabled = busy;
  createForm.setAttribute("aria-busy", String(busy));
  lookupForm.setAttribute("aria-busy", String(busy));
}

// Submit creates a new order. The API generates its ID and records its creation time.
createForm.addEventListener("submit", async (event) => {
  // Keep the page loaded. JavaScript sends the request instead of normal form navigation.
  event.preventDefault();
  setBusy(true);
  result.hidden = true;
  message.textContent = "Creating order…";
  try {
    const order = await request("/api/orders", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      // HTML inputs contain strings. Convert quantity to a JSON number before sending.
      body: JSON.stringify({ item: itemInput.value.trim(), quantity: Number(quantityInput.value) }),
    });
    // Keep the ID in the lookup field for the next learning step.
    orderIdInput.value = order.order_id;
    showOrder(order);
    message.textContent = "Order created. Check its status using the second form.";
  } catch (error) {
    message.textContent = error.message;
  } finally {
    setBusy(false);
  }
});

// Lookup reads an existing order. It does not create or process an order.
lookupForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  setBusy(true);
  result.hidden = true;
  message.textContent = "Reading order…";
  try {
    // Encode the ID as a single URL path segment. It must not introduce another route.
    const order = await request(`/api/orders/${encodeURIComponent(orderIdInput.value.trim())}`);
    showOrder(order);
    message.textContent = "Order loaded. Status remains created until we add a worker.";
  } catch (error) {
    message.textContent = error.message;
  } finally {
    setBusy(false);
  }
});
