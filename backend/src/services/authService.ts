import { PublicUser, UserEntity } from '../domain/entities.js';
import { UnauthorizedError, ValidationError } from '../domain/errors.js';
import { StocktakingStore } from '../domain/repositories.js';
import {
  signToken,
  TokenPayload,
  verifyPassword,
  verifyToken,
} from '../infrastructure/security.js';

export class AuthService {
  constructor(
    private readonly store: StocktakingStore,
    private readonly tokenSecret: string,
  ) {}

  login(username: string, password: string): { token: string; user: PublicUser } {
    if (!username.trim() || !password) {
      throw new ValidationError('Tên đăng nhập và mật khẩu là bắt buộc.');
    }

    const user = this.store.findUserByUsername(username.trim());
    if (!user || !user.active || !verifyPassword(password, user.passwordHash)) {
      throw new UnauthorizedError('Sai tên đăng nhập hoặc mật khẩu.');
    }

    const now = new Date().toISOString();
    this.store.updateUserLastLogin(user.id, now);
    const token = signToken(
      {
        sub: user.id,
        username: user.username,
        fullName: user.fullName,
        role: user.role,
      },
      this.tokenSecret,
    );

    return { token, user: this.toPublicUser({ ...user, lastLoginAt: now }) };
  }

  authenticateHeader(authorizationHeader: string | undefined): TokenPayload {
    if (!authorizationHeader?.startsWith('Bearer ')) {
      throw new UnauthorizedError();
    }
    const token = authorizationHeader.slice('Bearer '.length).trim();
    const payload = verifyToken(token, this.tokenSecret);
    if (!payload) {
      throw new UnauthorizedError();
    }
    return payload;
  }

  listUsers(): PublicUser[] {
    return this.store.listUsers().map((u) => this.toPublicUser(u));
  }

  private toPublicUser(user: UserEntity): PublicUser {
    const { passwordHash: _ignored, ...safe } = user;
    return safe;
  }
}
