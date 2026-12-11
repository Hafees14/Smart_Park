import { Injectable, Logger } from '@nestjs/common';
import { INotificationService } from '../interfaces/notification-service.interface';

@Injectable()
export class EmailNotificationService implements INotificationService {
  private readonly logger = new Logger('EmailNotificationService');

  async send(userId: string, title: string, body: string): Promise<void> {
    this.logger.log(`[EMAIL] -> user ${userId}: ${title} - ${body}`);
  }
}
