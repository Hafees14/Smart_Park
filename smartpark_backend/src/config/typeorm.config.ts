import { DataSource, DataSourceOptions } from 'typeorm';
import { config } from 'dotenv';

config();

export const typeOrmConfig: DataSourceOptions = {
  type: 'postgres',
  host: process.env.DB_HOST || 'localhost',
  port: parseInt(process.env.DB_PORT || '5432', 10),
  username: process.env.DB_USERNAME || 'smartpark',
  password: process.env.DB_PASSWORD || 'smartpark_dev_password',
  database: process.env.DB_NAME || 'smartpark',
  entities: [__dirname + '/../**/*.entity{.ts,.js}'],
  migrations: [__dirname + '/../database/migrations/*{.ts,.js}'],
  synchronize: process.env.NODE_ENV !== 'production', // dev convenience; use migrations in prod
  logging: process.env.NODE_ENV === 'development',
};

export default new DataSource(typeOrmConfig);
