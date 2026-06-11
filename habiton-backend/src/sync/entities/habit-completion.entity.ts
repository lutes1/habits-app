import { Entity, Column, PrimaryColumn, Index, Unique } from 'typeorm';

@Entity()
@Index(['habitId', 'date', 'userId'])
@Unique(['habitId', 'date', 'userId'])
export class HabitCompletion {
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
  habitId: string;

  @Column({ type: 'varchar' })
  date: string; // YYYY-MM-DD

  @Column()
  isCompleted: boolean;

  @Column({ type: 'varchar' })
  userId: string;
}
