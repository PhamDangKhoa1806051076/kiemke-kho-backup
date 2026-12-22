import React, { useState } from 'react';
import {
  Bot,
  Check,
  Download,
  Eye,
  EyeOff,
  Filter,
  Lock,
  ScanBarcode,
  Shield,
  User,
} from 'lucide-react';
import { Badge } from '../components/Badge';

interface LoginPageProps {
  onLogin: (role: 'manager' | 'admin') => void;
}

export const LoginPage: React.FC<LoginPageProps> = ({ onLogin }) => {
  const [username, setUsername] = useState('ql.binh@khotanbinh.vn');
  const [password, setPassword] = useState('••••••••••');
  const [showPassword, setShowPassword] = useState(false);
  const [remember, setRemember] = useState(true);
  const [forgotOpen, setForgotOpen] = useState(false);
  const [resetEmail, setResetEmail] = useState('ql.binh@khotanbinh.vn');
  const [resetSent, setResetSent] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const isAdmin = username.toLowerCase().includes('admin');
    onLogin(isAdmin ? 'admin' : 'manager');
  };

  return (
    <div className="flex min-h-screen flex-col lg:flex-row bg-[#f1f5f9]">
      {/* Left Brand Panel */}
      <div className="flex flex-1 flex-col justify-center bg-[#0f766e] px-8 py-12 text-white lg:px-18">
        <div className="mx-auto w-full max-w-[540px]">
          <div className="flex items-center gap-3">
            <div className="flex size-12 items-center justify-center rounded-[14px] bg-white text-[#0f766e]">
              <ScanBarcode className="size-7" />
            </div>
            <span className="text-[20px] font-bold tracking-tight">
              Kiểm Kê Kho · QL17-M
            </span>
          </div>

          <h1 className="mt-8 text-[34px] font-bold leading-[1.3] lg:text-[40px]">
            Quản trị kiểm kê kho minh bạch, có lưu vết
          </h1>

          <p className="mt-5 text-base leading-relaxed text-[#ccfbf1]">
            Đối chiếu tự động, duyệt chênh lệch và báo cáo cho kế toán – thuế
            trên một màn hình.
          </p>

          <div className="mt-10 space-y-5">
            {[
              {
                icon: Filter,
                text: 'Đối chiếu tự động: khớp · thừa · thiếu',
              },
              {
                icon: Shield,
                text: 'Duyệt điều chỉnh bắt buộc lý do, lịch sử không sửa được',
              },
              {
                icon: Download,
                text: 'Xuất báo cáo Excel trong ≤ 5 phút',
              },
              {
                icon: Bot,
                text: 'Chatbot AI hướng dẫn quy trình 24/7',
              },
            ].map((item, idx) => {
              const Icon = item.icon;
              return (
                <div key={idx} className="flex items-center gap-3.5">
                  <div className="flex size-9 shrink-0 items-center justify-center rounded-[10px] bg-white/15 text-white">
                    <Icon className="size-[18px]" />
                  </div>
                  <p className="text-[15px] font-medium text-white">
                    {item.text}
                  </p>
                </div>
              );
            })}
          </div>
        </div>
      </div>

      {/* Right Login Card */}
      <div className="flex flex-1 items-center justify-center px-4 py-12 sm:px-8">
        <div className="w-full max-w-[440px] rounded-[20px] border border-[#e2e8f0] bg-white p-8 sm:p-10 shadow-sm">
          <h2 className="text-[28px] font-bold text-[#0f172a]">Đăng nhập</h2>
          <p className="mt-2 text-sm text-[#475569]">
            Dành cho Quản lý kho / Chủ shop và Quản trị hệ thống
          </p>

          <form onSubmit={handleSubmit} className="mt-6 space-y-4">
            <div>
              <label className="block text-[13px] font-medium text-[#475569]">
                Tên đăng nhập hoặc email
              </label>
              <div className="mt-1.5 flex h-11 items-center gap-2.5 rounded-[10px] border border-[#e2e8f0] bg-white px-3 focus-within:border-[#0f766e]">
                <User className="size-[18px] text-[#94a3b8] shrink-0" />
                <input
                  type="text"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  className="w-full bg-transparent text-sm text-[#0f172a] focus:outline-none"
                  required
                />
              </div>
            </div>

            <div>
              <label className="block text-[13px] font-medium text-[#475569]">
                Mật khẩu
              </label>
              <div className="mt-1.5 flex h-11 items-center gap-2.5 rounded-[10px] border-2 border-[#0f766e] bg-white px-3">
                <Lock className="size-[18px] text-[#0f766e] shrink-0" />
                <input
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="w-full bg-transparent text-sm text-[#0f172a] focus:outline-none"
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((v) => !v)}
                  className="text-[#475569] hover:text-[#0f172a]"
                  aria-label="Hiện/ẩn mật khẩu"
                >
                  {showPassword ? (
                    <EyeOff className="size-[18px]" />
                  ) : (
                    <Eye className="size-[18px]" />
                  )}
                </button>
              </div>
            </div>

            <div className="flex items-center justify-between pt-1">
              <button
                type="button"
                onClick={() => setRemember((v) => !v)}
                className="flex items-center gap-2 text-sm text-[#0f172a]"
              >
                <span
                  className={`flex size-[18px] items-center justify-center rounded-[5px] border ${
                    remember
                      ? 'border-[#0f766e] bg-[#0f766e] text-white'
                      : 'border-[#cbd5e1] bg-white'
                  }`}
                >
                  {remember && <Check className="size-3" />}
                </span>
                Ghi nhớ đăng nhập
              </button>

              <button
                type="button"
                onClick={() => {
                  setResetSent(false);
                  setForgotOpen(true);
                }}
                className="text-sm font-semibold text-[#0f766e] hover:underline"
              >
                Quên mật khẩu?
              </button>
            </div>

            <button
              type="submit"
              className="mt-2 flex h-12 w-full items-center justify-center rounded-[12px] bg-[#0f766e] text-[15px] font-semibold text-white hover:bg-[#115e59] transition-colors"
            >
              Đăng nhập
            </button>
          </form>

          <hr className="my-5 border-[#e2e8f0]" />

          <div className="rounded-[12px] bg-[#f1f5f9] p-3.5">
            <p className="text-xs font-semibold text-[#0f172a]">
              Phân quyền theo 3 vai trò
            </p>
            <div className="mt-2.5 flex flex-wrap gap-1.5">
              <Badge tone="teal">Nhân viên kho</Badge>
              <Badge tone="blue">Quản lý kho / Chủ shop</Badge>
              <Badge tone="purple">Quản trị hệ thống</Badge>
            </div>
            <div className="mt-3 flex gap-2">
              <button
                type="button"
                onClick={() => onLogin('manager')}
                className="flex-1 rounded-lg border border-[#cbd5e1] bg-white px-2.5 py-1.5 text-xs font-medium text-[#0f172a] hover:border-[#0f766e]"
              >
                Vào nhanh: Quản lý kho
              </button>
              <button
                type="button"
                onClick={() => onLogin('admin')}
                className="flex-1 rounded-lg border border-[#cbd5e1] bg-white px-2.5 py-1.5 text-xs font-medium text-[#0f172a] hover:border-[#0f766e]"
              >
                Vào nhanh: Quản trị HT
              </button>
            </div>
          </div>

          <div className="mt-5 flex items-center gap-2 text-xs text-[#64748b]">
            <Lock className="size-3.5 shrink-0" />
            <span>HTTPS · JWT · mật khẩu băm · Chrome / Edge / Safari</span>
          </div>
        </div>
      </div>

      {/* Forgot Password Modal */}
      {forgotOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="w-full max-w-[400px] rounded-[16px] bg-white p-6 shadow-xl">
            <h3 className="text-lg font-bold text-[#0f172a]">
              Khôi phục mật khẩu
            </h3>
            <p className="mt-1 text-sm text-[#475569]">
              Nhập email tài khoản để nhận mã OTP đặt lại mật khẩu.
            </p>
            <input
              type="email"
              value={resetEmail}
              onChange={(e) => setResetEmail(e.target.value)}
              className="mt-4 h-11 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm focus:border-[#0f766e] focus:outline-none"
            />
            {resetSent && (
              <p className="mt-3 rounded-lg bg-[#dcfce7] px-3 py-2 text-xs font-medium text-[#16a34a]">
                Đã gửi mã OTP đến {resetEmail}.
              </p>
            )}
            <div className="mt-5 flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setForgotOpen(false)}
                className="rounded-[10px] border border-[#e2e8f0] px-4 py-2 text-sm font-medium text-[#475569]"
              >
                Đóng
              </button>
              <button
                type="button"
                onClick={() => setResetSent(true)}
                className="rounded-[10px] bg-[#0f766e] px-4 py-2 text-sm font-semibold text-white hover:bg-[#115e59]"
              >
                Gửi mã OTP
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
