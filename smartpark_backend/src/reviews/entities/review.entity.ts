import { Column, CreateDateColumn, Entity, JoinColumn, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { Booking } from '../../bookings/entities/booking.entity';

@Entity('reviews')
export class Review {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => Booking, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'bookingId' })
  booking: Booking;

  @Column({ unique: true })
  bookingId: string;

  @Column({ type: 'int' })
  rating: number; // 1-5

  @Column({ type: 'int', nullable: true })
  safetyRating: number;

  @Column({ type: 'int', nullable: true })
  cleanlinessRating: number;

  @Column({ type: 'int', nullable: true })
  accessibilityRating: number;

  @Column({ type: 'text', nullable: true })
  comment: string;

  @CreateDateColumn()
  createdAt: Date;
}
