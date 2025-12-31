// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title RandomNameToken - a tiny ERC20 that generates a pseudo-random name & symbol at deployment
/// @notice This is for demo/testing. The randomness uses block properties and is NOT secure.
contract RandomNameToken {
    // ERC20 state
    string private _name;
    string private _symbol;
    uint8 private _decimals = 18;
    uint256 private _totalSupply;

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    // ERC20 events
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /// @notice Deploys the token, picks a pseudo-random name & symbol, and mints initialSupply to deployer
    /// @param initialSupply The initial token supply (in whole tokens, will be scaled by decimals)
    constructor(uint256 initialSupply) {
        // Small wordlists for name generation
        string[8] memory adjectives = [
            "Red",
            "Blue",
            "Green",
            "Golden",
            "Silver",
            "Swift",
            "Brave",
            "Mighty"
        ];
        string[8] memory nouns = [
            "Fox",
            "Lion",
            "Hawk",
            "Tiger",
            "Whale",
            "Panda",
            "Eagle",
            "Wolf"
        ];

        // Pseudo-random seed (not secure)
        // Use block.prevrandao (post-merge) instead of block.difficulty
        bytes32 seed = keccak256(abi.encodePacked(block.timestamp, block.prevrandao, msg.sender));

        uint256 idxA = uint256(seed) % adjectives.length;
        uint256 idxN = (uint256(seed) >> 16) % nouns.length;

        string memory adj = adjectives[idxA];
        string memory noun = nouns[idxN];

        // Compose human-friendly name, e.g. "Blue Hawk Token"
        _name = string(abi.encodePacked(adj, " ", noun, " Token"));

        // Build a short symbol: first letters of adjective + noun + two-digit number, e.g. "BH42"
        bytes memory badj = bytes(adj);
        bytes memory bnoun = bytes(noun);

        bytes1 a0 = badj.length > 0 ? badj[0] : bytes1(0x00);
        bytes1 n0 = bnoun.length > 0 ? bnoun[0] : bytes1(0x00);

        uint256 num = (uint256(seed) >> 8) % 100; // 0..99
        _symbol = string(abi.encodePacked(a0, n0, _uintToString(num)));

        // Mint initialSupply (scaled by decimals) to deployer
        _mint(msg.sender, initialSupply * (10 ** uint256(_decimals)));
    }

    // ERC20 view functions
    function name() public view returns (string memory) {
        return _name;
    }

    function symbol() public view returns (string memory) {
        return _symbol;
    }

    function decimals() public view returns (uint8) {
        return _decimals;
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    // ERC20 actions
    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "ERC20: transfer amount exceeds allowance");
        _approve(from, msg.sender, currentAllowance - amount);
        _transfer(from, to, amount);
        return true;
    }

    // Internal implementations
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from zero");
        require(to != address(0), "ERC20: transfer to zero");
        uint256 fromBal = _balances[from];
        require(fromBal >= amount, "ERC20: transfer amount exceeds balance");
        _balances[from] = fromBal - amount;
        _balances[to] += amount;
        emit Transfer(from, to, amount);
    }

    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "ERC20: mint to zero");
        _totalSupply += amount;
        _balances[account] += amount;
        emit Transfer(address(0), account, amount);
    }

    function _burn(address account, uint256 amount) internal {
        require(account != address(0), "ERC20: burn from zero");
        uint256 bal = _balances[account];
        require(bal >= amount, "ERC20: burn amount exceeds balance");
        _balances[account] = bal - amount;
        _totalSupply -= amount;
        emit Transfer(account, address(0), amount);
    }

    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from zero");
        require(spender != address(0), "ERC20: approve to zero");
        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }

    // Helpers
    function _uintToString(uint256 v) internal pure returns (string memory) {
        // Simple decimal conversion for small numbers (sufficient for 0..99 here)
        if (v == 0) {
            return "0";
        }
        uint256 temp = v;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        uint256 index = digits - 1;
        temp = v;
        while (temp != 0) {
            buffer[index--] = bytes1(uint8(48 + uint256(temp % 10)));
            temp /= 10;
        }
        return string(buffer);
    }
}