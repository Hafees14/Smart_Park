import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ParkingSpace } from './entities/parking-space.entity';
import { CreateParkingDto } from './dto/create-parking.dto';
import { SearchParkingDto } from './dto/search-parking.dto';

@Injectable()
export class ParkingService {
  constructor(
    @InjectRepository(ParkingSpace) private readonly repo: Repository<ParkingSpace>,
  ) {}

  create(ownerId: string, dto: CreateParkingDto) {
    const space = this.repo.create({ ...dto, ownerId });
    return this.repo.save(space);
  }

  async findOne(id: string): Promise<ParkingSpace> {
    const space = await this.repo.findOne({ where: { id } });
    if (!space) throw new NotFoundException('Parking space not found.');
    return space;
  }

  listByOwner(ownerId: string) {
    return this.repo.find({ where: { ownerId } });
  }

  async update(id: string, ownerId: string, patch: Partial<CreateParkingDto & { isAvailable: boolean }>) {
    const space = await this.findOne(id);
    if (space.ownerId !== ownerId) {
      throw new ForbiddenException('You can only modify your own parking spaces.');
    }
    Object.assign(space, patch);
    return this.repo.save(space);
  }

  /**
   * Search nearby spaces using the Haversine formula directly in SQL,
   * filtered by price and vehicle type. Results within `radiusKm`, sorted by distance.
   */
  async search(query: SearchParkingDto): Promise<ParkingSpace[]> {
    const qb = this.repo.createQueryBuilder('space').where('space.isAvailable = true');

    if (query.maxPrice) {
      qb.andWhere('space.pricePerHour <= :maxPrice', { maxPrice: query.maxPrice });
    }
    if (query.vehicleType) {
      qb.andWhere('space.vehicleType = :vehicleType', { vehicleType: query.vehicleType });
    }

    if (query.latitude != null && query.longitude != null) {
      const radiusKm = query.radiusKm ?? 5;
      qb.addSelect(
        `(6371 * acos(cos(radians(:lat)) * cos(radians(space.latitude)) * cos(radians(space.longitude) - radians(:lng)) + sin(radians(:lat)) * sin(radians(space.latitude))))`,
        'distance_km',
      )
        .setParameters({ lat: query.latitude, lng: query.longitude })
        .having('distance_km <= :radiusKm', { radiusKm })
        .orderBy('distance_km', 'ASC');
      const { entities, raw } = await qb.getRawAndEntities();
      return entities.map((e, i) => ({ ...e, distanceKm: parseFloat(raw[i].distance_km) } as any));
    }

    return qb.getMany();
  }
}
