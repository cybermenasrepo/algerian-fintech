import {
  Entity, PrimaryGeneratedColumn, Column, CreateDateColumn,
  ManyToOne, JoinColumn, Index,
} from 'typeorm';
import { UserEntity } from '../../users/entities/user.entity';

@Entity('sessions')
export class SessionEntity {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Index()
  @Column({ name: 'user_id' })
  userId: string;

  @ManyToOne(() => UserEntity, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'user_id' })
  user: UserEntity;

  // Stored as bcrypt hash — never plain
  @Column({ name: 'refresh_token', unique: true, type: 'text' })
  refreshToken: string;

  // First 16 chars of the raw token — stored plain for fast indexed lookup.
  // This lets us find the right session with a WHERE query instead of loading
  // ALL sessions and bcrypt-comparing each one (N+1 vulnerability).
  @Index()
  @Column({ name: 'token_prefix', length: 16 })
  tokenPrefix: string;

  @Column({ name: 'device_info', type: 'jsonb', default: {} })
  deviceInfo: Record<string, unknown>;

  @Column({ name: 'ip_address', nullable: true, length: 45 })
  ipAddress?: string;

  @Column({ name: 'is_revoked', default: false })
  isRevoked: boolean;

  @Column({ name: 'expires_at', type: 'timestamptz' })
  expiresAt: Date;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  isExpired(): boolean {
    return new Date() > this.expiresAt;
  }
}
