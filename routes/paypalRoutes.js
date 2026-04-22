const express = require("express");
const router = express.Router();
const axios = require("axios");
const Order = require("../models/Order");
const { protect } = require("../middleware/authMiddleware");

const PAYPAL_BASE = "https://api-m.sandbox.paypal.com";
const CLIENT_ID = process.env.PAYPAL_CLIENT_ID;
const SECRET = process.env.PAYPAL_SECRET;

const getAccessToken = async () => {
  const response = await axios.post(
    `${PAYPAL_BASE}/v1/oauth2/token`,
    "grant_type=client_credentials",
    {
      auth: { username: CLIENT_ID, password: SECRET },
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
    }
  );
  return response.data.access_token;
};


router.post("/create-order", protect, async (req, res) => {
  try {
    const { items, totalAmount } = req.body;

    if (!items || items.length === 0) {
      return res.status(400).json({ msg: "No items in cart" });
    }

    const accessToken = await getAccessToken();

    
    const response = await axios.post(
      `${PAYPAL_BASE}/v2/checkout/orders`,
      {
        intent: "CAPTURE",
        purchase_units: [
          {
            description: "Watch Store Order",
            amount: {
              currency_code: "USD",
              value: parseFloat(totalAmount).toFixed(2),
            },
          },
        ],
        application_context: {
          brand_name: "Watch Store",
          landing_page: "NO_PREFERENCE",
          user_action: "PAY_NOW",
          return_url: "https://watchstore.com/success",
          cancel_url: "https://watchstore.com/cancel",
        },
      },
      {
        headers: {
          Authorization: `Bearer ${accessToken}`,
          "Content-Type": "application/json",
        },
      }
    );

    const paypalOrder = response.data;

    
    const order = new Order({
      user: req.user._id,
      items: items.map((item) => ({
        name: item.name,
        brand: item.brand || "",
        price: item.price,
        quantity: item.quantity,
        image: item.image || "",
      })),
      totalAmount: parseFloat(totalAmount),
      paypalOrderId: paypalOrder.id,
      status: "pending",
    });
    await order.save();

    
    const approvalUrl = paypalOrder.links.find(
      (link) => link.rel === "approve"
    )?.href;

    res.json({
      orderId: paypalOrder.id,
      approvalUrl,
      dbOrderId: order._id,
    });
  } catch (err) {
    console.error("PayPal create order error:", err.response?.data || err.message);
    res.status(500).json({ msg: err.message });
  }
});


router.post("/capture-order", protect, async (req, res) => {
  try {
    const { paypalOrderId } = req.body;

    const accessToken = await getAccessToken();

    const response = await axios.post(
      `${PAYPAL_BASE}/v2/checkout/orders/${paypalOrderId}/capture`,
      {},
      {
        headers: {
          Authorization: `Bearer ${accessToken}`,
          "Content-Type": "application/json",
        },
      }
    );

    const captureData = response.data;

    if (captureData.status === "COMPLETED") {
      const order = await Order.findOneAndUpdate(
        { paypalOrderId },
        {
          status: "paid",
          paypalPaymentId:
            captureData.purchase_units[0].payments.captures[0].id,
        },
        { new: true }
      );

      res.json({ success: true, order, captureData });
    } else {
      res.status(400).json({ msg: "Payment not completed", captureData });
    }
  } catch (err) {
    console.error("PayPal capture error:", err.response?.data || err.message);
    res.status(500).json({ msg: err.message });
  }
});


router.get("/orders", protect, async (req, res) => {
  try {
    const orders = await Order.find({ user: req.user._id }).sort({
      createdAt: -1,
    });
    res.json(orders);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
});

module.exports = router;