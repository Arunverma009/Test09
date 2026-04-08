import { LightningElement } from 'lwc';

export default class YoutubePage extends LightningElement {
    shorts = [
        { id: 1, title: 'VENOM', thumbnail: 'https://i.ytimg.com/vi/ZZa9Jc6x8vE/hqdefault.jpg' },
        { id: 2, title: 'Netflix Tech Stack', thumbnail: 'https://i.ytimg.com/vi/4xduQ0yAKjc/hqdefault.jpg' },
        { id: 3, title: 'Movie', thumbnail: 'https://i.ytimg.com/vi/5Q4F2CjLsnY/hqdefault.jpg' }
    ];

    videos = [
        { id: 1, title: 'Learning LWC with Real Examples', channel: 'Salesforce Devs', views: '120K views', timeAgo: '2 days ago', thumbnail: 'https://i.ytimg.com/vi/CVjUJ5Y5TtQ/hqdefault.jpg' },
        { id: 2, title: 'Build Salesforce Projects from Scratch', channel: 'Trailblazer Academy', views: '98K views', timeAgo: '1 week ago', thumbnail: 'https://i.ytimg.com/vi/9FZqg9tXn7U/hqdefault.jpg' },
        { id: 3, title: 'Top 10 LWC Interview Questions', channel: 'Code with Arun', views: '75K views', timeAgo: '3 days ago', thumbnail: 'https://i.ytimg.com/vi/fn9Vz2DQuC4/hqdefault.jpg' }
    ];
}