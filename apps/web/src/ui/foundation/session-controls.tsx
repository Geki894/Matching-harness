import {
  logoutAllDevices,
  logoutCurrent,
} from "../../../app/(app)/session-actions";

export function SessionControls() {
  return (
    <div className="session-controls" aria-label="Quản lý phiên đăng nhập">
      <form action={logoutCurrent}>
        <button className="link-button" type="submit">
          Đăng xuất
        </button>
      </form>
      <form action={logoutAllDevices}>
        <button className="link-button" type="submit">
          Đăng xuất tất cả thiết bị
        </button>
      </form>
    </div>
  );
}
