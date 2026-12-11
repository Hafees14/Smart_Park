import { Module } from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import { PushNotificationService } from './services/push-notification.service';
import { EmailNotificationService } from './services/email-notification.service';

@Module({
  providers: [NotificationsService, PushNotificationService, EmailNotificationService],
  exports: [NotificationsService],
})
export class NotificationsModule {}
