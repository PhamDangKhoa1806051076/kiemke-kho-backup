import React from 'react';

interface ErrorBoundaryState {
  hasError: boolean;
}

interface ErrorBoundaryProps {
  children: React.ReactNode;
}

export class ErrorBoundary extends React.Component<
  ErrorBoundaryProps,
  ErrorBoundaryState
> {
  override state: ErrorBoundaryState = { hasError: false };

  static getDerivedStateFromError(): ErrorBoundaryState {
    return { hasError: true };
  }

  override render() {
    if (this.state.hasError) {
      return (
        <div className="rounded-[16px] border border-[#fecaca] bg-[#fef2f2] p-6 text-center">
          <p className="text-base font-bold text-[#dc2626]">
            Đã xảy ra lỗi hiển thị màn hình
          </p>
          <p className="mt-1 text-sm text-[#475569]">
            Vui lòng tải lại trang hoặc chọn mục khác từ thanh điều hướng.
          </p>
          <button
            type="button"
            onClick={() => this.setState({ hasError: false })}
            className="mt-4 rounded-[10px] bg-[#0f766e] px-4 py-2 text-sm font-semibold text-white hover:bg-[#115e59]"
          >
            Thử lại
          </button>
        </div>
      );
    }
    return this.props.children;
  }
}
