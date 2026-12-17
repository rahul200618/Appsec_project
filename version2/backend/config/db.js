import mongoose from "mongoose";
import dns from "node:dns";
import { readSecret } from "./secrets.js";

// Defence in depth against NoSQL operator injection ({"$ne": null} style payloads):
// objects containing $-operators inside a query filter are neutralised.
mongoose.set("sanitizeFilter", true);

const MAX_RETRIES = 5;
const RETRY_DELAY_MS = 3000;

export async function connectDB() {
  const mongoURI = readSecret("mongo_uri", "MONGO_URI");
  if (mongoURI.startsWith("mongodb+srv://")) {
    dns.setServers(["8.8.8.8", "1.1.1.1"]);
  }

  for (let attempt = 1; attempt <= MAX_RETRIES; attempt++) {
    try {
      await mongoose.connect(mongoURI);
      console.log("MongoDB connected");
      return;
    } catch (err) {
      if (attempt === MAX_RETRIES) {
        throw err;
      }
      console.warn(
        `MongoDB connection attempt ${attempt}/${MAX_RETRIES} failed (${err.message}); retrying in ${RETRY_DELAY_MS / 1000}s...`
      );
      await new Promise((resolve) => setTimeout(resolve, RETRY_DELAY_MS));
    }
  }
}
