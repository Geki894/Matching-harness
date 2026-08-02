"use client";

import { useEffect, useState } from "react";
import { CheckCircle2, X, XCircle } from "lucide-react";

export function FlashToast({
  message,
  tone = "success",
}: {
  message: string;
  tone?: "success" | "error";
}) {
  const [visible, setVisible] = useState(true);

  useEffect(() => {
    const timeout = window.setTimeout(() => setVisible(false), 5000);
    return () => window.clearTimeout(timeout);
  }, []);

  if (!visible) return null;
  const Icon = tone === "success" ? CheckCircle2 : XCircle;
  return (
    <div className={`flash-toast flash-toast--${tone}`} role="status" aria-live="polite">
      <Icon size={20} aria-hidden="true" />
      <span>{message}</span>
      <button type="button" onClick={() => setVisible(false)} aria-label="Đóng thông báo">
        <X size={18} aria-hidden="true" />
      </button>
    </div>
  );
}
