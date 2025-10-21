import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { TitleService, Title } from '../../services/title.service';

@Component({
  selector: 'app-titles',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './titles.component.html',
  styleUrl: './titles.component.css'
})
export class TitlesComponent implements OnInit {
  titles: Title[] = [];
  loading = false;
  error: string | null = null;

  constructor(private titleService: TitleService) {}

  ngOnInit(): void {
    this.loadTitles();
  }

  loadTitles(): void {
    this.loading = true;
    this.error = null;

    this.titleService.getTitles().subscribe({
      next: (data) => {
        this.titles = data;
        this.loading = false;
      },
      error: (err) => {
        this.error = 'Gagal mengambil data dari server';
        this.loading = false;
        console.error('Error:', err);
      }
    });
  }
}
