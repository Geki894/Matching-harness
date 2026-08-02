"use client";

import { createContext, useContext, useState, type ReactNode } from "react";

const tabs = [
  ["overview", "Tổng quan", "Email, lời mời và liên kết nhanh"],
  ["approval", "Phê duyệt", "Hồ sơ và đề xuất cần quyết định"],
  ["operations", "Vận hành", "Delivery, Calendar và cuộc họp"],
  ["enforcement", "Kỷ luật & tranh chấp", "Báo cáo, chế tài và kháng nghị"],
] as const;

type AdminTab = (typeof tabs)[number][0];
const AdminTabContext = createContext<AdminTab>("overview");

export function AdminTabs({ children }: { children: ReactNode }) {
  const [activeTab, setActiveTab] = useState<AdminTab>("overview");
  const activeLabel = tabs.find(([value]) => value === activeTab)?.[1];

  return (
    <AdminTabContext.Provider value={activeTab}>
      <nav
        className="admin-tabs"
        aria-label="Các khu vực quản trị"
        role="tablist"
      >
        {tabs.map(([value, label, description]) => (
          <button
            key={value}
            type="button"
            id={`admin-tab-${value}`}
            className={activeTab === value ? "is-active" : undefined}
            aria-selected={activeTab === value}
            aria-controls={`admin-tab-panel-${value}`}
            role="tab"
            onClick={() => setActiveTab(value)}
          >
            <strong>{label}</strong>
            <small>{description}</small>
          </button>
        ))}
      </nav>
      <p className="admin-tab-context" role="status">
        Đang xem: <strong>{activeLabel}</strong>
      </p>
      <div className="admin-tab-panels">{children}</div>
    </AdminTabContext.Provider>
  );
}

export function AdminTabPanel({
  value,
  children,
}: {
  value: AdminTab;
  children: ReactNode;
}) {
  const activeTab = useContext(AdminTabContext);
  return (
    <section
      role="tabpanel"
      aria-hidden={activeTab !== value}
      aria-labelledby={`admin-tab-${value}`}
      hidden={activeTab !== value}
      id={`admin-tab-panel-${value}`}
      className="admin-tab-panel"
    >
      {children}
    </section>
  );
}
