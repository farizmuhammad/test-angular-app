import { Routes } from '@angular/router';
import { TitlesComponent } from './pages/titles/titles.component';

export const routes: Routes = [
  { path: '', redirectTo: '/titles', pathMatch: 'full' },
  { path: 'titles', component: TitlesComponent }
];
