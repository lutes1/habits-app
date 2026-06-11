import { Entity, Column, PrimaryColumn, Index, Unique } from 'typeorm';

@Entity()
@Index(['challengeId', 'date', 'userId'])
@Unique(['challengeId', 'date', 'userId'])
export class ChallengeCompletion {
  @PrimaryColumn()
  id: string;

  @Column({ type: 'varchar' })
  createdAt: string;

  @Column({ type: 'varchar' })
  updatedAt: string;

  @Column()
  isDeleted: boolean;

  @Column({ type: 'varchar', nullable: true })
  deletedAt: string | null;

  @Column({ type: 'varchar' })
  challengeId: string;

  @Column({ type: 'varchar' })
  date: string; // YYYY-MM-DD

  @Column()
  isCompleted: boolean;

  @Column({ type: 'varchar' })
  userId: string;
}
