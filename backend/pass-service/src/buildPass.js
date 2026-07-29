import { PKPass } from "passkit-generator";
import fs from "node:fs";
import path from "node:path";

const CERTS_DIR = path.resolve(import.meta.dirname, "../certs");
const MODEL_DIR = path.resolve(import.meta.dirname, "../model.pass");

// Matches Support/Theme.swift's urgency palette so the Wallet pass reads
// the same as the in-app card.
const URGENCY_COLORS = {
  urgent: { background: "rgb(193,68,46)", label: "rgb(255,255,255)" }, // StatusUrgent
  soon: { background: "rgb(181,129,31)", label: "rgb(255,255,255)" }, // StatusSoon
  safe: { background: "rgb(74,122,94)", label: "rgb(255,255,255)" }, // StatusSafe
};

export function urgencyFromDueDate(dueDate) {
  const days = Math.ceil((new Date(dueDate) - new Date()) / 86_400_000);
  if (days < 7) return "urgent";
  if (days <= 30) return "soon";
  return "safe";
}

/**
 * @param {{ id: string, title: string, dueDate: string, categoryName: string }} item
 * @returns {Promise<Buffer>} signed .pkpass file contents
 */
export async function buildPass(item) {
  const urgency = urgencyFromDueDate(item.dueDate);
  const colors = URGENCY_COLORS[urgency];

  const pass = await PKPass.from(
    {
      model: MODEL_DIR,
      certificates: {
        wwdr: fs.readFileSync(path.join(CERTS_DIR, "wwdr.pem")),
        signerCert: fs.readFileSync(path.join(CERTS_DIR, "signerCert.pem")),
        signerKey: fs.readFileSync(path.join(CERTS_DIR, "signerKey.pem")),
        signerKeyPassphrase: process.env.PASS_P12_PASSWORD,
      },
    },
    {
      serialNumber: item.id,
      description: item.title,
      backgroundColor: colors.background,
      labelColor: colors.label,
      foregroundColor: colors.label,
      ...(process.env.PASS_WEB_SERVICE_URL
        ? {
            webServiceURL: process.env.PASS_WEB_SERVICE_URL,
            authenticationToken: signAuthToken(item.id),
          }
        : {}),
    }
  );

  pass.type = "generic";
  pass.primaryFields.push({ key: "title", label: "Jatuh Tempo", value: item.title });
  pass.secondaryFields.push({
    key: "dueDate",
    label: "Tanggal",
    value: item.dueDate,
    dateStyle: "PKDateStyleMedium",
  });
  pass.auxiliaryFields.push({ key: "category", label: "Kategori", value: item.categoryName });

  return pass.getAsBuffer();
}

function signAuthToken(itemId) {
  // Placeholder: replace with a real per-pass token (e.g. HMAC of itemId +
  // secret) once the webServiceURL update-push flow is implemented.
  return `${itemId}.${process.env.PASS_AUTH_TOKEN_SECRET}`;
}
