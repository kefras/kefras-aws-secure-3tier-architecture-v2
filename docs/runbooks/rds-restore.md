# Runbook: RDS Point-in-Time Restore Failover

## Purpose
Standard operating procedure for executing data recovery to mitigate critical data corruption events and updating downstream compute environments.

## Execution Steps

1. **Initiate Restore**
   Identify the safe snapshot recovery point inside AWS Backup. Run the restore sequence via AWS CLI:
   ```bash
   aws backup start-restore-job \
     --recovery-point-arn "arn:aws:backup:us-east-1:178777954852:recovery-point:fd76441e-56a2-49aa-a21f-70f64ba41922" \
     --metadata '{"dbInstanceIdentifier":"dev-db-instance-restored","vpcId":"dev-vpc"}' \
     --iam-role-arn "arn:aws:iam::178777954852:role/aws-backup-service-role"