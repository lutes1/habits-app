import { Entity, Column, PrimaryColumn } from 'typeorm';

@Entity()
export class Habit {
  @PrimaryColumn()
  id: string;

  @Column({ type: 'varchar' })
  createdAt: string; // ISO 8601 with milliseconds

  @Column({ type: 'varchar' })
  updatedAt: string; // ISO 8601 with milliseconds

  @Column()
  isDeleted: boolean;

  @Column({ type: 'varchar', nullable: true })
  deletedAt: string | null;

  @Column({ type: 'varchar' })
  title: string;

  @Column({ type: 'varchar', nullable: true })
  description: string | null;

  @Column({ type: 'int' })
  order: number;

  @Column('simple-json')
  activeDays: string[];

  @Column({ type: 'varchar' })
  userId: string;
}
