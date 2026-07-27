"use client";

import { useEffect, useRef, useState } from "react";

type MotionMode = "animated" | "static" | "paused";

export function NetworkHero() {
  const sectionRef = useRef<HTMLElement>(null);
  const [motionMode, setMotionMode] = useState<MotionMode>("static");
  const [isReducedMotion, setIsReducedMotion] = useState(false);
  const [heroFailed, setHeroFailed] = useState(false);

  useEffect(() => {
    const forceStatic =
      new URLSearchParams(window.location.search).get("hero") === "tinh" ||
      window.__MENTOR_BOOKING_FORCE_STATIC_HERO__ === true;
    const forceFailure = window.__MENTOR_BOOKING_FORCE_HERO_FAILURE__ === true;
    setHeroFailed(forceFailure);
    const mediaQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
    const updateMotionPreference = () => {
      setIsReducedMotion(mediaQuery.matches);
      setMotionMode(
        forceStatic || forceFailure || mediaQuery.matches
          ? "static"
          : "animated",
      );
    };

    updateMotionPreference();
    mediaQuery.addEventListener("change", updateMotionPreference);

    const onVisibilityChange = () => {
      if (document.hidden) setMotionMode("paused");
      else if (!forceStatic && !forceFailure && !mediaQuery.matches)
        setMotionMode("animated");
    };
    document.addEventListener("visibilitychange", onVisibilityChange);

    const observer = new IntersectionObserver(
      ([entry]) => {
        if (!entry?.isIntersecting) setMotionMode("paused");
        else if (
          !forceStatic &&
          !forceFailure &&
          !mediaQuery.matches &&
          !document.hidden
        )
          setMotionMode("animated");
      },
      { threshold: 0.15 },
    );
    if (sectionRef.current) observer.observe(sectionRef.current);

    return () => {
      mediaQuery.removeEventListener("change", updateMotionPreference);
      document.removeEventListener("visibilitychange", onVisibilityChange);
      observer.disconnect();
    };
  }, []);

  const toggleMotion = () => {
    if (isReducedMotion || heroFailed) return;
    setMotionMode((current) =>
      current === "animated" ? "paused" : "animated",
    );
  };

  return (
    <section className="hero" ref={sectionRef} aria-labelledby="hero-title">
      <div className="hero__copy">
        <p className="eyebrow">NỀN TẢNG KẾT NỐI KHỞI NGHIỆP</p>
        <h1 id="hero-title">Đưa dự án đến đúng người có thể giúp nó tiến xa</h1>
        <p className="hero__summary">
          Mentor Booking kết nối nhóm sinh viên và startup với mentor hoặc nhà
          đầu tư, đồng thời thống nhất lịch và nguồn lực trong một luồng rõ
          ràng.
        </p>
        <div className="hero__actions">
          <a className="button button--primary" href="#chon-loi-vao">
            Đăng nhập
          </a>
          <a className="button button--secondary" href="#cach-hoat-dong">
            Xem cách hoạt động
          </a>
        </div>
        <button
          className="motion-control"
          type="button"
          onClick={toggleMotion}
          disabled={isReducedMotion || heroFailed}
          aria-live="polite"
        >
          {heroFailed
            ? "Mô phỏng tạm dừng do lỗi hiển thị"
            : isReducedMotion || motionMode === "static"
              ? "Hiển thị tĩnh"
              : motionMode === "paused"
                ? "Phát lại mô phỏng"
                : "Tạm dừng mô phỏng"}
        </button>
      </div>

      <div
        className="hero__visual"
        data-motion={motionMode}
        data-fallback={heroFailed ? "hero-failure" : "none"}
        data-testid="hero-network"
        aria-hidden="true"
      >
        <svg viewBox="0 0 640 470" focusable="false">
          <defs>
            <linearGradient id="connection" x1="0" x2="1">
              <stop stopColor="#F26F21" />
              <stop offset="0.54" stopColor="#0B57A4" />
              <stop offset="1" stopColor="#0E5A36" />
            </linearGradient>
          </defs>
          <path
            className="network-line network-line--one"
            d="M102 108 C255 80, 300 205, 464 168"
          />
          <path
            className="network-line network-line--two"
            d="M118 302 C250 345, 350 292, 500 330"
          />
          <path
            className="network-line network-line--three"
            d="M178 205 C285 178, 342 185, 468 250"
          />
          <g className="node node--project node--one">
            <rect x="48" y="60" width="144" height="88" rx="18" />
            <text x="72" y="96">
              Dự án EdTech
            </text>
            <text x="72" y="122">
              Sản phẩm · AI
            </text>
          </g>
          <g className="node node--project node--two">
            <rect x="68" y="258" width="158" height="88" rx="18" />
            <text x="92" y="294">
              Dự án GreenTech
            </text>
            <text x="92" y="320">
              Tác động · Bền vững
            </text>
          </g>
          <g className="node node--expert node--one">
            <rect x="446" y="120" width="142" height="88" rx="18" />
            <text x="470" y="156">
              Mentor công nghệ
            </text>
            <text x="470" y="182">
              Khả dụng
            </text>
          </g>
          <g className="node node--expert node--two">
            <rect x="458" y="282" width="132" height="88" rx="18" />
            <text x="482" y="318">
              Nhà đầu tư
            </text>
            <text x="482" y="344">
              Quan tâm
            </text>
          </g>
          <g className="meeting-card">
            <rect x="238" y="174" width="170" height="122" rx="22" />
            <circle cx="269" cy="210" r="10" />
            <text x="292" y="214">
              Lịch hẹn phù hợp
            </text>
            <text x="263" y="248">
              Thứ năm · 14:00
            </text>
            <rect x="263" y="261" width="100" height="12" rx="6" />
          </g>
        </svg>
      </div>
    </section>
  );
}

declare global {
  interface Window {
    __MENTOR_BOOKING_FORCE_STATIC_HERO__?: boolean;
    __MENTOR_BOOKING_FORCE_HERO_FAILURE__?: boolean;
  }
}
