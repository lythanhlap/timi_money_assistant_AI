const cron = require('node-cron');
const CronModel = require('../models/cron.model');
const aiService = require('../services/ai.service');
const notificationService = require('../services/notification.service');

const startDailyAiJob = () => {
  // Mỗi ngày lúc 08:00 server time
  cron.schedule('0 8 * * *', async () => {
    console.log('Running daily AI suggestion job...');

    try {
      const users = await CronModel.getAllUsers();

      for (const user of users) {
        const suggestions = await aiService.generate(user.id);

        if (suggestions.length > 0) {
          await notificationService.sendToUser(user.id, {
            title: 'Gợi ý tài chính mới',
            content: `Bạn có ${suggestions.length} gợi ý tài chính mới hôm nay.`,
            type: 'general'
          });
        }
      }

      console.log('Daily AI suggestion job completed');
    } catch (error) {
      console.error('Daily AI suggestion job failed:', error.message);
    }
  });
};

module.exports = {
  startDailyAiJob
};