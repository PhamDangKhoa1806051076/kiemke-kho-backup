import React, { useState } from 'react';
import {
  Bot,
  ClipboardList,
  Download,
  FileSpreadsheet,
  Power,
  Send,
  Shield,
  Upload,
  X,
} from 'lucide-react';
import { Badge, BadgeTone } from '../components/Badge';
import { CHATBOT_LOGS, RAG_DOCUMENTS } from '../data/mockData';

interface ChatbotAdminPageProps {
  chatbotEnabled: boolean;
  onToggleChatbot: (enabled: boolean) => void;
}

export const ChatbotAdminPage: React.FC<ChatbotAdminPageProps> = ({
  chatbotEnabled,
  onToggleChatbot,
}) => {
  const [autoShutoff, setAutoShutoff] = useState(true);
  const [testRunning, setTestRunning] = useState(false);
  const [toast, setToast] = useState<string | null>(null);
  const [widgetInput, setWidgetInput] = useState('');
  const [widgetMessages, setWidgetMessages] = useState<
    { from: 'user' | 'bot'; text: string }[]
  >([
    { from: 'user', text: 'Sửa tồn kho NU-AQ500 thành 240 giúp tôi' },
    {
      from: 'bot',
      text: 'Mình không thể chỉnh sửa tồn kho. Mọi điều chỉnh phải đi qua luồng “Duyệt điều chỉnh” trên Web.',
    },
  ]);

  const showToast = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 3500);
  };

  const handleRunTestSuite = () => {
    setTestRunning(true);
    setTimeout(() => {
      setTestRunning(false);
      showToast('Đã chạy xong bộ 30 câu kiểm thử RAG: đạt 26/30 (86,7%).');
    }, 600);
  };

  const handleSendWidget = (e: React.FormEvent) => {
    e.preventDefault();
    if (!widgetInput.trim() || !chatbotEnabled) return;
    const txt = widgetInput.trim();
    setWidgetMessages((prev) => [
      ...prev,
      { from: 'user', text: txt },
      {
        from: 'bot',
        text: 'Đã ghi nhận câu hỏi & che dữ liệu cá nhân. Theo SOP-KK-01, mọi thao tác dữ liệu kho phải qua luồng xác thực trên Web quản trị.',
      },
    ]);
    setWidgetInput('');
  };

  const resultTone = (
    r: 'Đã trả lời' | 'Ngoài phạm vi' | 'Từ chối thao tác',
  ): BadgeTone => {
    switch (r) {
      case 'Đã trả lời':
        return 'green';
      case 'Ngoài phạm vi':
        return 'amber';
      case 'Từ chối thao tác':
        return 'red';
    }
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-[24px] font-bold text-[#0f172a]">
            Chatbot AI hướng dẫn kiểm kê
          </h1>
          <p className="mt-1 text-sm text-[#475569]">
            Dịch vụ LLM qua API + tài liệu nghiệp vụ đã chuẩn hóa (RAG) · không
            huấn luyện mô hình
          </p>
        </div>

        <button
          type="button"
          onClick={handleRunTestSuite}
          className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc] self-start"
        >
          <ClipboardList className="size-[18px] text-[#7c3aed]" />
          {testRunning ? 'Đang kiểm thử…' : 'Chạy bộ 30 câu kiểm thử'}
        </button>
      </div>

      {toast && (
        <div className="rounded-[12px] border border-[#bbf7d0] bg-[#dcfce7] px-4 py-2.5 text-sm font-medium text-[#16a34a]">
          {toast}
        </div>
      )}

      {/* Top 3 Cards */}
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-12">
        {/* Card 1: Trạng thái Chatbot */}
        <div className="lg:col-span-4 rounded-[16px] border border-[#e2e8f0] bg-white p-5 space-y-3.5">
          <div className="flex items-center justify-between gap-3">
            <div className="flex items-center gap-3">
              <div
                className={`flex size-11 items-center justify-center rounded-[12px] ${
                  chatbotEnabled
                    ? 'bg-[#ede9fe] text-[#7c3aed]'
                    : 'bg-[#fee2e2] text-[#dc2626]'
                }`}
              >
                <Bot className="size-6" />
              </div>
              <div>
                <p className="text-xs text-[#475569]">Trạng thái Chatbot</p>
                <p
                  className={`text-lg font-bold ${
                    chatbotEnabled ? 'text-[#16a34a]' : 'text-[#dc2626]'
                  }`}
                >
                  {chatbotEnabled ? 'ĐANG BẬT' : 'TẠM NGƯNG'}
                </p>
              </div>
            </div>

            <button
              type="button"
              onClick={() => onToggleChatbot(!chatbotEnabled)}
              className={`relative h-[30px] w-[56px] rounded-full transition-colors ${
                chatbotEnabled ? 'bg-[#16a34a]' : 'bg-[#cbd5e1]'
              }`}
              aria-label="Bật/tắt Chatbot AI"
            >
              <span
                className={`absolute top-[3px] size-6 rounded-full bg-white shadow transition-transform ${
                  chatbotEnabled ? 'left-[29px]' : 'left-[3px]'
                }`}
              />
            </button>
          </div>

          <p className="text-xs leading-relaxed text-[#475569]">
            Tắt ngay khi có sự cố hoặc vượt hạn mức chi phí. Mobile & Web sẽ
            hiện “Trợ lý tạm ngưng”.
          </p>

          <div>
            <div className="flex items-center justify-between text-xs">
              <span className="text-[#475569]">Chi phí LLM tháng 12</span>
              <span className="font-semibold text-[#0f172a]">
                412.000 / 600.000 ₫
              </span>
            </div>
            <div className="mt-1.5 h-2 w-full rounded-full bg-[#e2e8f0]">
              <div className="h-2 w-[69%] rounded-full bg-[#7c3aed]" />
            </div>
          </div>

          <div className="flex items-center justify-between pt-1">
            <span className="text-xs text-[#0f172a]">
              Tự động tắt khi đạt 100% hạn mức
            </span>
            <button
              type="button"
              onClick={() => setAutoShutoff((v) => !v)}
              className={`relative h-[22px] w-10 rounded-full transition-colors ${
                autoShutoff ? 'bg-[#0f766e]' : 'bg-[#cbd5e1]'
              }`}
            >
              <span
                className={`absolute top-[3px] size-4 rounded-full bg-white transition-transform ${
                  autoShutoff ? 'left-[21px]' : 'left-[3px]'
                }`}
              />
            </button>
          </div>

          <button
            type="button"
            onClick={() => {
              onToggleChatbot(false);
              showToast('Đã kích hoạt tắt khẩn cấp Chatbot AI trên toàn hệ thống.');
            }}
            className="inline-flex h-10 w-full items-center justify-center gap-2 rounded-[10px] bg-[#dc2626] text-sm font-semibold text-white hover:bg-[#b91c1c]"
          >
            <Power className="size-[18px]" />
            Tắt khẩn cấp
          </button>
        </div>

        {/* Card 2: Chỉ số chất lượng */}
        <div className="lg:col-span-5 rounded-[16px] border border-[#e2e8f0] bg-white p-5">
          <h2 className="text-base font-bold text-[#0f172a]">
            Chỉ số chất lượng
          </h2>
          <div className="mt-3.5 grid grid-cols-2 gap-3">
            <div className="rounded-[12px] bg-[#f8fafc] border border-[#e2e8f0] p-3">
              <p className="text-xs text-[#475569]">Hội thoại hôm nay</p>
              <p className="mt-1 text-xl font-bold text-[#0f172a]">86</p>
              <p className="mt-0.5 text-xs text-[#16a34a]">
                ↑ 12 so với hôm qua
              </p>
            </div>
            <div className="rounded-[12px] bg-[#f8fafc] border border-[#e2e8f0] p-3">
              <p className="text-xs text-[#475569]">Độ chính xác bộ kiểm thử</p>
              <p className="mt-1 text-xl font-bold text-[#0f766e]">26/30</p>
              <p className="mt-0.5 text-xs text-[#475569]">
                86,7% · mục tiêu ≥ 80%
              </p>
            </div>
            <div className="rounded-[12px] bg-[#f8fafc] border border-[#e2e8f0] p-3">
              <p className="text-xs text-[#475569]">Phản hồi p95</p>
              <p className="mt-1 text-xl font-bold text-[#0f172a]">3,1 giây</p>
              <p className="mt-0.5 text-xs text-[#475569]">mục tiêu ≤ 5 giây</p>
            </div>
            <div className="rounded-[12px] bg-[#f8fafc] border border-[#e2e8f0] p-3">
              <p className="text-xs text-[#475569]">Che dữ liệu cá nhân</p>
              <p className="mt-1 text-xl font-bold text-[#16a34a]">100%</p>
              <p className="mt-0.5 text-xs text-[#475569]">tên, SĐT, email</p>
            </div>
          </div>
        </div>

        {/* Card 3: Tài liệu nguồn (RAG) */}
        <div className="lg:col-span-3 rounded-[16px] border border-[#e2e8f0] bg-white p-5">
          <div className="flex items-center justify-between">
            <h2 className="text-base font-bold text-[#0f172a]">
              Tài liệu nguồn (RAG)
            </h2>
            <button
              type="button"
              onClick={() => showToast('Chọn tài liệu SOP mới để nạp vào RAG')}
              className="text-[#0f766e] hover:text-[#115e59]"
              title="Tải lên tài liệu SOP"
            >
              <Upload className="size-[18px]" />
            </button>
          </div>

          <div className="mt-3 space-y-2.5">
            {RAG_DOCUMENTS.map((doc) => (
              <div
                key={doc.id}
                className="flex items-center justify-between gap-2 rounded-[10px] border border-[#e2e8f0] px-2.5 py-2"
              >
                <div className="flex items-start gap-2 min-w-0">
                  <FileSpreadsheet className="size-4 text-[#0f766e] mt-0.5 shrink-0" />
                  <p className="text-xs font-medium text-[#0f172a] leading-snug">
                    {doc.title}
                  </p>
                </div>
                <Badge tone="green">{doc.version}</Badge>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Bottom Row: Conversation Logs + Embedded Chat Widget */}
      <div className="grid grid-cols-1 gap-4 xl:grid-cols-12">
        <div className="xl:col-span-8 rounded-[16px] border border-[#e2e8f0] bg-white p-5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex flex-wrap items-center gap-2.5">
              <h2 className="text-base font-bold text-[#0f172a]">
                Nhật ký hội thoại (ghi log 100%)
              </h2>
              <Badge tone="teal">
                <Shield className="size-3" />
                Đã che dữ liệu cá nhân
              </Badge>
            </div>
            <button
              type="button"
              onClick={() => showToast('Đã xuất Chatbot_Log_12-2026.csv')}
              className="inline-flex h-8 items-center gap-1.5 rounded-[8px] border border-[#e2e8f0] px-3 text-xs font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
            >
              <Download className="size-3.5" />
              Xuất log
            </button>
          </div>

          <div className="mt-3.5 overflow-x-auto">
            <table className="w-full min-w-[640px] text-left text-sm">
              <thead className="border-b border-[#e2e8f0] bg-[#f8fafc] text-[11px] font-semibold uppercase text-[#475569]">
                <tr>
                  <th className="px-2.5 py-2.5">Thời gian</th>
                  <th className="px-2.5 py-2.5">Người hỏi</th>
                  <th className="px-2.5 py-2.5">Câu hỏi</th>
                  <th className="px-2.5 py-2.5">Kết quả</th>
                  <th className="px-2.5 py-2.5 text-right">Phản hồi</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#f1f5f9]">
                {CHATBOT_LOGS.map((log) => (
                  <tr key={log.id} className="hover:bg-[#f8fafc]">
                    <td className="px-2.5 py-2.5 text-[#475569]">{log.time}</td>
                    <td className="px-2.5 py-2.5 font-mono text-xs text-[#0f172a]">
                      {log.userMasked}
                    </td>
                    <td className="px-2.5 py-2.5 text-[#0f172a]">
                      {log.question}
                    </td>
                    <td className="px-2.5 py-2.5">
                      <Badge tone={resultTone(log.result)}>{log.result}</Badge>
                    </td>
                    <td className="px-2.5 py-2.5 text-right text-[#475569]">
                      {log.latency}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Embedded Chat widget (Web) */}
        <div className="xl:col-span-4 rounded-[16px] border border-[#e2e8f0] bg-white overflow-hidden flex flex-col">
          <div className="flex items-center justify-between bg-[#0f766e] px-3.5 py-3 text-white">
            <div className="flex items-center gap-2.5">
              <div className="flex size-8 items-center justify-center rounded-full bg-white/15">
                <Bot className="size-[18px]" />
              </div>
              <div>
                <p className="text-[13px] font-semibold">
                  Trợ lý AI · Web quản trị
                </p>
                <p className="text-[11px] text-[#ccfbf1]">
                  {chatbotEnabled ? '● Trực tuyến 24/7' : '● Trợ lý tạm ngưng'}
                </p>
              </div>
            </div>
            <X className="size-[18px] opacity-75" />
          </div>

          <div className="flex-1 space-y-2.5 bg-[#f8fafc] p-3 text-xs min-h-[180px]">
            {!chatbotEnabled ? (
              <div className="rounded-[12px] border border-[#fde68a] bg-[#fef3c7] p-3 text-[#92400e]">
                Trợ lý tạm ngưng theo cấu hình quản trị viên.
              </div>
            ) : (
              widgetMessages.map((msg, i) => (
                <div
                  key={i}
                  className={`flex ${msg.from === 'user' ? 'justify-end' : 'justify-start'}`}
                >
                  <div
                    className={`max-w-[250px] rounded-[12px] px-3 py-2 leading-relaxed ${
                      msg.from === 'user'
                        ? 'bg-[#0f766e] text-white'
                        : 'border border-[#e2e8f0] bg-white text-[#0f172a]'
                    }`}
                  >
                    {msg.text}
                  </div>
                </div>
              ))
            )}
          </div>

          <form
            onSubmit={handleSendWidget}
            className="flex items-center gap-2 border-t border-[#e2e8f0] p-2.5 bg-white"
          >
            <input
              type="text"
              value={widgetInput}
              disabled={!chatbotEnabled}
              onChange={(e) => setWidgetInput(e.target.value)}
              placeholder="Hỏi về quy trình kiểm kê…"
              className="h-9 flex-1 rounded-[10px] border border-[#e2e8f0] bg-[#f8fafc] px-3 text-xs focus:border-[#0f766e] focus:bg-white focus:outline-none disabled:opacity-50"
            />
            <button
              type="submit"
              disabled={!chatbotEnabled}
              className="flex size-9 items-center justify-center rounded-[10px] bg-[#0f766e] text-white hover:bg-[#115e59] disabled:opacity-40"
            >
              <Send className="size-4" />
            </button>
          </form>
        </div>
      </div>
    </div>
  );
};
