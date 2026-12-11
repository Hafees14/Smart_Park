import { Injectable, Logger } from '@nestjs/common';
import { INotificationService } from '../interfaces/notification-service.interface';

/**
 * Firebase Cloud Messaging push notifications.
 * Wire in the `firebase-admin` SDK here once a service account is available;
 * stubbed with logging so the rest of the app can depend on this today.
 */
@Injectable()
export class PushNotificationService implements INotificationService {
  private readonly logger = new Logger('PushNotificationService');

  async send(userId: string, title: string, body: string, data?: Record<string, any>): Promise<void> {
    this.logger.log(`[PUSH] -> user ${userId}: ${title} - ${body} ${data ? JSON.stringify(data) : ''}`);
  }
}
