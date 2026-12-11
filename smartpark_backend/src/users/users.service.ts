import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { User } from './entities/user.entity';
import { Vehicle } from './entities/vehicle.entity';
import { CreateVehicleDto } from './dto/create-vehicle.dto';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private readonly userRepo: Repository<User>,

    @InjectRepository(Vehicle)
    private readonly vehicleRepo: Repository<Vehicle>,
  ) {}

  async findById(id: string): Promise<User> {
    const user = await this.userRepo.findOne({
      where: { id },
    });

    if (!user) {
      throw new NotFoundException('User not found.');
    }

    return user;
  }

  async findByEmailWithPassword(email: string): Promise<User | null> {
    return this.userRepo
      .createQueryBuilder('user')
      .addSelect('user.passwordHash')
      .where('user.email = :email', { email })
      .getOne();
  }

  async findByEmail(email: string): Promise<User | null> {
    return this.userRepo.findOne({
      where: { email },
    });
  }

  async findByPhone(phone: string): Promise<User | null> {
    return this.userRepo.findOne({
      where: { phone },
    });
  }

  async create(partial: Partial<User>): Promise<User> {
    const user = this.userRepo.create(partial);
    return this.userRepo.save(user);
  }

  async update(user: User): Promise<User> {
    return this.userRepo.save(user);
  }

  async addVehicle(
    userId: string,
    dto: CreateVehicleDto,
  ): Promise<Vehicle> {
    const vehicle = this.vehicleRepo.create({
      ...dto,
      userId,
    });

    return this.vehicleRepo.save(vehicle);
  }

  async listVehicles(userId: string): Promise<Vehicle[]> {
    return this.vehicleRepo.find({
      where: { userId },
    });
  }
}

