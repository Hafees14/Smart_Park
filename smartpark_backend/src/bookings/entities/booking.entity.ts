import {
  Column, CreateDateColumn, Entity, JoinColumn, ManyToOne, PrimaryGeneratedColumn, UpdateDateColumn,
} from 'typeorm';
import { User } from '../../users/entities/user.entity';
import { ParkingSpace } from '../../parking/entities/parking-space.entity';
import { BookingStatus } from '../../common/enums/booking-status.enum';

@Entity('bookings')
export class Booking {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @ManyToOne(() => User, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'driverId' })
  driver: User;

  @Column()
  driverId: string;

  @ManyToOne(() => ParkingSpace, { onDelete: 'CASCADE' })
  @JoinColumn({ name: 'parkingSpaceId' })
  parkingSpace: ParkingSpace;

  @Column()
  parkingSpaceId: string;

  @Column({ type: 'timestamptz' })
  startTime: Date;

  @Column({ type: 'timestamptz' })
  endTime: Date;

  @Column({ type: 'enum', enum: BookingStatus, default: BookingStatus.PENDING })
  status: BookingStatus;

  @Column({ type: 'decimal', precision: 10, scale: 2 })
  amount: number;

  // minutes of buffer consumed via the premium buffer feature for this booking's extension, if any
  @Column({ type: 'int', default: 0 })
  premiumBufferMinutesUsed: number;

  @CreateDateColumn()
  createdAt: Date;

  @UpdateDateColumn()
  updatedAt: Date;
}
