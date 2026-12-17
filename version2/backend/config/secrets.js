import fs from "node:fs";

/**
 * Reads a runtime secret from Docker Compose (/run/secrets/<name>),
 * falling back to an environment variable for local non-Docker/CI runs.
 */
export function readSecret(name, envVar) {
  const filePath = `/run/secrets/${name}`;
  if (fs.existsSync(filePath)) {
    const value = fs.readFileSync(filePath, "utf8").trim();
    if (value) {
      return value;
    }
  }

  if (envVar && process.env[envVar]) {
    const envValue = process.env[envVar].trim();
    if (envValue) {
      return envValue;
    }
  }

  throw new Error(`Required secret missing: ${name}`);
}
