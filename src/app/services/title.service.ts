import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';

export interface Title {
  _id?: string;
  title: string;
  createdAt?: Date;
}

@Injectable({
  providedIn: 'root'
})
export class TitleService {
  private apiUrl = `${environment.apiUrl}/titles`;

  constructor(private http: HttpClient) { }

  getTitles(): Observable<Title[]> {
    return this.http.get<Title[]>(this.apiUrl);
  }

  addTitle(title: string): Observable<any> {
    return this.http.post(this.apiUrl, { title });
  }
}
