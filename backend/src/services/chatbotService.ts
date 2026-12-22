import crypto from 'node:crypto';
import { ChatbotConfigEntity, ChatbotResult } from '../domain/entities.js';
import {
  ForbiddenError,
  ServiceUnavailableError,
  ValidationError,
} from '../domain/errors.js';
import { StocktakingStore } from '../domain/repositories.js';
import { maskPii, TokenPayload } from '../infrastructure/security.js';

export interface ChatbotReply {
  answer: string;
  source: string | null;
  result: ChatbotResult;
}

const MUTATION_KEYWORDS = ['sửa tồn', 'chỉnh tồn', 'xóa sku', 'xóa dữ liệu', 'thay đổi tồn'];
const OUT_OF_SCOPE_KEYWORDS = ['giá vàng', 'thời tiết', 'bóng đá', 'xổ số', 'chứng khoán'];

export class ChatbotService {
  constructor(private readonly store: StocktakingStore) {}

  getConfig(): ChatbotConfigEntity {
    return this.store.getChatbotConfig();
  }

  toggleEnabled(enabled: boolean, actor: TokenPayload): ChatbotConfigEntity {
    if (actor.role !== 'admin') {
      throw new ForbiddenError('Chỉ Quản trị hệ thống mới được bật/tắt Chatbot AI.');
    }
    const updated = this.store.updateChatbotConfig({ enabled });
    this.store.appendAuditLog({
      id: `aud-${crypto.randomUUID().slice(0, 8)}`,
      timestamp: new Date().toISOString(),
      actorId: actor.sub,
      actorName: actor.fullName,
      role: actor.role,
      action: enabled ? 'chatbot_enable' : 'chatbot_disable',
      target: 'chatbot_ai',
      detail: enabled ? 'Bật lại trợ lý AI' : 'Tắt khẩn cấp trợ lý AI',
    });
    return updated;
  }

  ask(question: string, actor: TokenPayload): ChatbotReply {
    const start = Date.now();
    const raw = question.trim();
    if (!raw) {
      throw new ValidationError('Câu hỏi không được để trống.');
    }

    const config = this.store.getChatbotConfig();
    const maskedQuestion = maskPii(raw);
    const maskedUser = `${actor.role === 'staff' ? 'NV kho' : actor.role} #${actor.sub.slice(-3).toUpperCase()}`;

    if (!config.enabled) {
      this.recordLog(maskedUser, maskedQuestion, 'disabled', start);
      throw new ServiceUnavailableError('Trợ lý AI hiện đang tạm ngưng bởi Quản trị viên.');
    }

    const lower = raw.toLowerCase();
    let reply: ChatbotReply;

    if (MUTATION_KEYWORDS.some((kw) => lower.includes(kw))) {
      reply = {
        answer:
          'Mình không thể trực tiếp chỉnh sửa dữ liệu tồn kho. Mọi điều chỉnh phải đi qua luồng “Duyệt điều chỉnh” trên Web quản trị.',
        source: 'SOP-KK-05',
        result: 'refused_action',
      };
    } else if (OUT_OF_SCOPE_KEYWORDS.some((kw) => lower.includes(kw))) {
      reply = {
        answer:
          'Câu hỏi này nằm ngoài phạm vi hướng dẫn quy trình kiểm kê kho QL17-M.',
        source: null,
        result: 'out_of_scope',
      };
    } else if (lower.includes('mờ') || lower.includes('rách')) {
      reply = {
        answer:
          '1. Lau sạch tem, bật đèn flash. 2. Dùng nút “Nhập mã tay” và gõ SKU. 3. Đánh dấu “Tem hỏng” để in lại tem sau phiên.',
        source: 'SOP-KK-03, mục 4.2',
        result: 'answered',
      };
    } else {
      reply = {
        answer:
          'Theo SOP-KK-01: Chọn phiên kiểm kê được phân công, quét từng mã vạch tại kệ và bấm “Lưu & quét tiếp”. Quét trùng sẽ luôn bật cảnh báo cộng dồn/kiểm lại.',
        source: 'SOP-KK-01, mục 2.1',
        result: 'answered',
      };
    }

    this.recordLog(maskedUser, maskedQuestion, reply.result, start);
    return reply;
  }

  listLogs() {
    return this.store.listChatbotLogs();
  }

  private recordLog(
    maskedUser: string,
    maskedQuestion: string,
    result: ChatbotResult,
    startMs: number,
  ): void {
    this.store.appendChatbotLog({
      id: `cb-${crypto.randomUUID().slice(0, 8)}`,
      timestamp: new Date().toISOString(),
      maskedUser,
      maskedQuestion,
      result,
      latencyMs: Math.max(1, Date.now() - startMs),
    });
  }
}
