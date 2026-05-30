// import app
// get PORT 
// run server


const app = require("./app");
const { startDailyAiJob } = require('./jobs/daily-ai.job');
const { startNotificationJobs } = require('./jobs/notification.job');

const PORT = process.env.PORT || 3000;
const HOST_NAME = process.env.HOST_NAME;
app.listen(PORT,'0.0.0.0', () => {
  console.log(`Server running at http://${HOST_NAME}:${PORT}`);

  startDailyAiJob();
  startNotificationJobs();
});
