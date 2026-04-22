const express = require("express");
const router = express.Router();
const Watch = require("../models/Watch"); // Fixed: was "../models/watch" (case mismatch)
const multer = require("multer");
const cloudinary = require("../config/cloudinary");
const { protect } = require("../middleware/authMiddleware");

const storage = multer.memoryStorage();
const upload = multer({ storage });


const uploadToCloudinary = (buffer) => {
  return new Promise((resolve, reject) => {
    const stream = cloudinary.uploader.upload_stream(
      { folder: "watches" },
      (error, result) => {
        if (error) reject(error);
        else resolve(result);
      }
    );
    stream.end(buffer);
  });
};


router.post("/add", protect, upload.single("image"), async (req, res) => {
  try {
    let imageUrl = "";

    if (req.file) {
      const result = await uploadToCloudinary(req.file.buffer);
      imageUrl = result.secure_url;
    }

    const watch = new Watch({
      name: req.body.name,
      brand: req.body.brand,
      price: req.body.price,
      description: req.body.description,
      stock: req.body.stock,
      image: imageUrl,
    });

    await watch.save();
    res.status(201).json(watch);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

router.get("/", async (req, res) => {
  try {
    const watches = await Watch.find();
    res.json(watches);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});


router.get("/:id", async (req, res) => {
  try {
    const watch = await Watch.findById(req.params.id);
    if (!watch) return res.status(404).json({ error: "Watch not found" });
    res.json(watch);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});


router.put("/:id", protect, async (req, res) => {
  try {
    const watch = await Watch.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
    });
    if (!watch) return res.status(404).json({ error: "Watch not found" });
    res.json(watch);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});


router.delete("/:id", protect, async (req, res) => {
  try {
    const watch = await Watch.findByIdAndDelete(req.params.id);
    if (!watch) return res.status(404).json({ error: "Watch not found" });
    res.json({ message: "Watch deleted successfully" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});



router.post("/add-url", protect, async (req, res) => {
  try {
    const { name, brand, price, description, stock, image } = req.body;

    if (!name || !brand || !price) {
      return res.status(400).json({ error: "Name, brand and price are required" });
    }

    const watch = new Watch({
      name,
      brand,
      price,
      description: description || "",
      stock: stock || 0,
      image: image || "",
    });

    await watch.save();
    res.status(201).json(watch);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;