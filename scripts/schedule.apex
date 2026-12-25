String job = 'CRM Intelligent nightly';
if ([SELECT COUNT() FROM CronTrigger WHERE CronJobDetail.Name = :job AND State IN ('WAITING','ACQUIRED','EXECUTING')] == 0) {
    System.schedule(job, '0 0 2 * * ?', new LeadScoreRefresh());
}
