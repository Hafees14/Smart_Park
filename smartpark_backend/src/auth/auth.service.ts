import {
  ConflictException,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';
import { randomInt } from 'crypto';
import { UsersService } from '../users/users.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { RequestOtpDto } from './dto/request-otp.dto';
import { VerifyOtpDto } from './dto/verify-otp.dto';

const SALT_ROUNDS = 12;

interface OtpRecord {
  otp: string;
  expiresAt: number;
  attempts: number;
}

// Development OTP storage.
// OTPs are kept in memory and will be cleared when the backend restarts.
const otpStore = new Map<string, OtpRecord>();

const OTP_EXPIRY_MS = 5 * 60 * 1000; // 5 minutes
const MAX_OTP_ATTEMPTS = 5;

@Injectable()
export class AuthService {
  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
  ) {}

  private async issueTokens(
    userId: string,
    email: string,
    role: string,
  ) {
    const payload = { sub: userId, email, role };

    const accessToken = await this.jwtService.signAsync(payload, {
      secret: process.env.JWT_ACCESS_SECRET,
      expiresIn: process.env.JWT_ACCESS_EXPIRES_IN || '15m',
    });

    const refreshToken = await this.jwtService.signAsync(payload, {
      secret: process.env.JWT_REFRESH_SECRET,
      expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d',
    });

    return { accessToken, refreshToken };
  }

  async register(dto: RegisterDto) {
    const existing = await this.usersService.findByEmail(dto.email);

    if (existing) {
      throw new ConflictException(
        'An account with this email already exists.',
      );
    }

    const passwordHash = await bcrypt.hash(
      dto.password,
      SALT_ROUNDS,
    );

    const user = await this.usersService.create({
      name: dto.name,
      email: dto.email,
      phone: dto.phone,
      passwordHash,
      role: dto.role,
    });

    const tokens = await this.issueTokens(
      user.id,
      user.email,
      user.role,
    );

    return {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
      },
      ...tokens,
    };
  }

  async login(dto: LoginDto) {
    const user = await this.usersService.findByEmailWithPassword(
      dto.email,
    );

    if (!user) {
      throw new UnauthorizedException(
        'Invalid email or password.',
      );
    }

    const passwordMatches = await bcrypt.compare(
      dto.password,
      user.passwordHash,
    );

    if (!passwordMatches) {
      throw new UnauthorizedException(
        'Invalid email or password.',
      );
    }

    if (!user.isActive) {
      throw new UnauthorizedException(
        'This account has been deactivated.',
      );
    }

    const tokens = await this.issueTokens(
      user.id,
      user.email,
      user.role,
    );

    return {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
      },
      ...tokens,
    };
  }

  async requestOtp(dto: RequestOtpDto) {
    const phone = dto.phone.trim();

    const user = await this.usersService.findByPhone(phone);

    if (!user) {
      throw new NotFoundException(
        'No account found with this phone number.',
      );
    }

    if (user.isPhoneVerified) {
      return {
        message: 'Phone number is already verified.',
      };
    }

    const otp = randomInt(100000, 1000000).toString();

    otpStore.set(phone, {
      otp,
      expiresAt: Date.now() + OTP_EXPIRY_MS,
      attempts: 0,
    });

    // DEVELOPMENT ONLY:
    // Print the OTP in the backend terminal.
    console.log('');
    console.log('========================================');
    console.log(`SMARTPARK OTP for ${phone}: ${otp}`);
    console.log('Expires in: 5 minutes');
    console.log('========================================');
    console.log('');

    return {
      message: 'OTP generated successfully.',
    };
  }

  async verifyOtp(dto: VerifyOtpDto) {
    const phone = dto.phone.trim();
    const otp = dto.otp.trim();

    const record = otpStore.get(phone);

    if (!record) {
      throw new UnauthorizedException(
        'OTP not found. Please request a new OTP.',
      );
    }

    if (Date.now() > record.expiresAt) {
      otpStore.delete(phone);

      throw new UnauthorizedException(
        'OTP has expired. Please request a new OTP.',
      );
    }

    if (record.attempts >= MAX_OTP_ATTEMPTS) {
      otpStore.delete(phone);

      throw new UnauthorizedException(
        'Too many incorrect attempts. Please request a new OTP.',
      );
    }

    if (record.otp !== otp) {
      record.attempts += 1;

      throw new UnauthorizedException('Invalid OTP.');
    }

    const user = await this.usersService.findByPhone(phone);

    if (!user) {
      throw new NotFoundException('User not found.');
    }

    user.isPhoneVerified = true;

    await this.usersService.update(user);

    // OTP can no longer be reused.
    otpStore.delete(phone);

    const tokens = await this.issueTokens(
      user.id,
      user.email,
      user.role,
    );

    return {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        phone: user.phone,
        role: user.role,
        isPhoneVerified: true,
      },
      ...tokens,
    };
  }

  async refresh(refreshToken: string) {
    try {
      const payload = await this.jwtService.verifyAsync(
        refreshToken,
        {
          secret: process.env.JWT_REFRESH_SECRET,
        },
      );

      const tokens = await this.issueTokens(
        payload.sub,
        payload.email,
        payload.role,
      );

      return tokens;
    } catch {
      throw new UnauthorizedException(
        'Refresh token is invalid or expired. Please log in again.',
      );
    }
  }
}
