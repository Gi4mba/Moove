// SPDX-License-Identifier: MIT
pragma solidity 0.8.39;

enum Cities {
    Amsterdam,
    Berlin,
    Lisbon,
    London,
    Madrid,
    Paris,
    Rome,
    Tokyo,
    Vienna,
    WashingtonDC
}

enum MeansOfTransport {
    Bicycle,
    Car,
    Scooter
}

struct TokenTraits {
    Cities city;
    MeansOfTransport vehicle;
}
