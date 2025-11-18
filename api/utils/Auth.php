<?php

class Auth {
    public static function getUserId() {
        return '0c8d40f9-c3a7-11f0-a1fa-bc2411abf67b';
    }
    
    public static function getUser() {
        return [
            'id' => '0c8d40f9-c3a7-11f0-a1fa-bc2411abf67b',
            'email' => 'rohan.bhosale@cybaemtech.com',
            'role' => 'admin'
        ];
    }
    
    public static function isAuthenticated() {
        return true;
    }
}
