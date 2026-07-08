// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ProductStore {

    address public owner;

    struct Product {
        uint256 id;
        string title;
        uint256 price;
        address seller;
        bool isAvailable;
    }

    mapping(uint256 => Product) private products;
    mapping(address => mapping(uint256 => bool)) private purchased;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    function createProduct(
        uint256 _id,
        string memory _title,
        uint256 _price
    ) public onlyOwner {

        require(_price > 0, "Price must be greater than zero");
        require(products[_id].id == 0, "Product already exists");

        products[_id] = Product({
            id: _id,
            title: _title,
            price: _price,
            seller: owner,
            isAvailable: true
        });
    }

    function getProduct(uint256 _id)
        public
        view
        returns (
            uint256,
            string memory,
            uint256,
            address,
            bool
        )
    {
        Product memory p = products[_id];

        return (
            p.id,
            p.title,
            p.price,
            p.seller,
            p.isAvailable
        );
    }

    function updateProduct(
        uint256 _id,
        string memory _title,
        uint256 _price
    ) public onlyOwner {

        require(products[_id].id != 0, "Product does not exist");
        require(_price > 0, "Price must be greater than zero");

        products[_id].title = _title;
        products[_id].price = _price;
    }

    function deactivateProduct(uint256 _id)
        public
        onlyOwner
    {
        require(products[_id].id != 0, "Product does not exist");

        products[_id].isAvailable = false;
    }

    function buyProduct(uint256 _id)
        public
        payable
    {
        Product storage p = products[_id];

        require(p.id != 0, "Product not found");
        require(p.isAvailable, "Product is not available");
        require(!purchased[msg.sender][_id], "Product already purchased");
        require(msg.value >= p.price, "Not enough ETH");

        purchased[msg.sender][_id] = true;
    }

    function checkPurchase(
        address _buyer,
        uint256 _id
    )
        public
        view
        returns(bool)
    {
        return purchased[_buyer][_id];
    }

    function withdraw()
        public
        onlyOwner
    {
        payable(owner).transfer(address(this).balance);
    }

    function getContractBalance()
        public
        view
        returns(uint256)
    {
        return address(this).balance;
    }
}