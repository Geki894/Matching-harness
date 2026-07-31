"use client";

import { useEffect, useRef, useState } from "react";

type MotionMode = "animated" | "static" | "paused";

import { Sparkles, ArrowRight, Play, Pause } from "lucide-react";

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
        <p className="eyebrow" style={{ display: "inline-flex", alignItems: "center", gap: "6px" }}>
          <Sparkles size={14} /> NỀN TẢNG KẾT NỐI KHỞI NGHIỆP
        </p>
        <h1 id="hero-title">Đưa dự án đến đúng người có thể giúp nó tiến xa</h1>
        <p className="hero__summary">
          Mentor Booking kết nối nhóm sinh viên và startup với mentor hoặc nhà
          đầu tư, đồng thời thống nhất lịch và nguồn lực trong một luồng rõ
          ràng.
        </p>
        <div className="hero__actions">
          <a className="button button--primary" href="#chon-loi-vao">
            Đăng nhập ngay <ArrowRight size={16} />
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
          style={{ display: "inline-flex", alignItems: "center", gap: "6px" }}
        >
          {motionMode === "animated" ? <Pause size={14} /> : <Play size={14} />}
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
        style={{ padding: "16px", display: "flex", alignItems: "center", justifyContent: "center" }}
      >
        <img
          src="/hero-illustration.png"
          alt="Minh họa kết nối Mentor Booking"
          style={{ width: "100%", height: "100%", objectFit: "cover", borderRadius: "16px", boxShadow: "0 10px 25px rgba(0,0,0,0.1)" }}
        />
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
